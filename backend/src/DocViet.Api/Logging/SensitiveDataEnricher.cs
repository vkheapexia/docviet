using Serilog.Core;
using Serilog.Events;

namespace DocViet.Api.Logging;

public sealed class SensitiveDataEnricher : ILogEventEnricher
{
    public void Enrich(LogEvent logEvent, ILogEventPropertyFactory propertyFactory)
    {
        ArgumentNullException.ThrowIfNull(logEvent);
        ArgumentNullException.ThrowIfNull(propertyFactory);

        List<LogEventProperty>? updates = null;

        foreach (KeyValuePair<string, LogEventPropertyValue> entry in logEvent.Properties)
        {
            if (SensitiveDataRedactor.IsSensitiveKey(entry.Key))
            {
                updates ??= [];
                updates.Add(new LogEventProperty(
                    entry.Key,
                    new ScalarValue(SensitiveDataRedactor.RedactedPlaceholder)));
                continue;
            }

            if (SensitiveDataRedactor.IsEmailKey(entry.Key))
            {
                string? raw = entry.Value is ScalarValue scalar ? scalar.Value?.ToString() : entry.Value.ToString();
                updates ??= [];
                updates.Add(new LogEventProperty(
                    entry.Key,
                    new ScalarValue(SensitiveDataRedactor.MaskEmail(raw))));
                continue;
            }

            if (TryRedactNested(entry.Value, out LogEventPropertyValue? redacted))
            {
                updates ??= [];
                updates.Add(new LogEventProperty(entry.Key, redacted!));
            }
        }

        if (updates is null)
        {
            return;
        }

        foreach (LogEventProperty update in updates)
        {
            logEvent.AddOrUpdateProperty(update);
        }
    }

    private static bool TryRedactNested(LogEventPropertyValue value, out LogEventPropertyValue? redacted)
    {
        switch (value)
        {
            case StructureValue structure:
                return TryRedactStructure(structure, out redacted);

            case DictionaryValue dictionary:
                return TryRedactDictionary(dictionary, out redacted);

            case SequenceValue sequence:
                return TryRedactSequence(sequence, out redacted);

            default:
                redacted = null;
                return false;
        }
    }

    private static bool TryRedactStructure(StructureValue structure, out LogEventPropertyValue? redacted)
    {
        bool changed = false;
        var properties = new List<LogEventProperty>(structure.Properties.Count);

        foreach (LogEventProperty property in structure.Properties)
        {
            if (SensitiveDataRedactor.IsSensitiveKey(property.Name))
            {
                properties.Add(new LogEventProperty(
                    property.Name,
                    new ScalarValue(SensitiveDataRedactor.RedactedPlaceholder)));
                changed = true;
            }
            else if (SensitiveDataRedactor.IsEmailKey(property.Name))
            {
                string? raw = property.Value is ScalarValue scalar ? scalar.Value?.ToString() : property.Value.ToString();
                properties.Add(new LogEventProperty(
                    property.Name,
                    new ScalarValue(SensitiveDataRedactor.MaskEmail(raw))));
                changed = true;
            }
            else if (TryRedactNested(property.Value, out LogEventPropertyValue? nested))
            {
                properties.Add(new LogEventProperty(property.Name, nested!));
                changed = true;
            }
            else
            {
                properties.Add(property);
            }
        }

        redacted = changed ? new StructureValue(properties, structure.TypeTag) : null;
        return changed;
    }

    private static bool TryRedactDictionary(DictionaryValue dictionary, out LogEventPropertyValue? redacted)
    {
        bool changed = false;
        var elements = new List<KeyValuePair<ScalarValue, LogEventPropertyValue>>(dictionary.Elements.Count);

        foreach (KeyValuePair<ScalarValue, LogEventPropertyValue> pair in dictionary.Elements)
        {
            string? keyName = pair.Key.Value?.ToString();
            if (SensitiveDataRedactor.IsSensitiveKey(keyName))
            {
                elements.Add(new KeyValuePair<ScalarValue, LogEventPropertyValue>(
                    pair.Key,
                    new ScalarValue(SensitiveDataRedactor.RedactedPlaceholder)));
                changed = true;
            }
            else if (SensitiveDataRedactor.IsEmailKey(keyName))
            {
                string? raw = pair.Value is ScalarValue scalar ? scalar.Value?.ToString() : pair.Value.ToString();
                elements.Add(new KeyValuePair<ScalarValue, LogEventPropertyValue>(
                    pair.Key,
                    new ScalarValue(SensitiveDataRedactor.MaskEmail(raw))));
                changed = true;
            }
            else if (TryRedactNested(pair.Value, out LogEventPropertyValue? nested))
            {
                elements.Add(new KeyValuePair<ScalarValue, LogEventPropertyValue>(pair.Key, nested!));
                changed = true;
            }
            else
            {
                elements.Add(pair);
            }
        }

        redacted = changed ? new DictionaryValue(elements) : null;
        return changed;
    }

    private static bool TryRedactSequence(SequenceValue sequence, out LogEventPropertyValue? redacted)
    {
        bool changed = false;
        var elements = new List<LogEventPropertyValue>(sequence.Elements.Count);

        foreach (LogEventPropertyValue element in sequence.Elements)
        {
            if (TryRedactNested(element, out LogEventPropertyValue? nested))
            {
                elements.Add(nested!);
                changed = true;
            }
            else
            {
                elements.Add(element);
            }
        }

        redacted = changed ? new SequenceValue(elements) : null;
        return changed;
    }
}
