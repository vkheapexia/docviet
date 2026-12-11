using System.Diagnostics.CodeAnalysis;
using System.Reflection;
using Serilog.Core;
using Serilog.Events;

namespace DocViet.Api.Logging;

public sealed class SensitiveDataDestructuringPolicy : IDestructuringPolicy
{
    public bool TryDestructure(
        object value,
        ILogEventPropertyValueFactory propertyValueFactory,
        [NotNullWhen(true)] out LogEventPropertyValue? result)
    {
        ArgumentNullException.ThrowIfNull(value);
        ArgumentNullException.ThrowIfNull(propertyValueFactory);

        Type type = value.GetType();
        if (type.IsPrimitive ||
            type.IsEnum ||
            value is string ||
            value is decimal ||
            value is Guid ||
            value is DateTime ||
            value is DateTimeOffset ||
            value is TimeSpan ||
            value is Uri ||
            value is System.Collections.IEnumerable)
        {
            result = null;
            return false;
        }

        PropertyInfo[] properties = type.GetProperties(BindingFlags.Public | BindingFlags.Instance);
        bool hasSensitiveProperty = false;
        foreach (PropertyInfo property in properties)
        {
            if (property.CanRead &&
                property.GetIndexParameters().Length == 0 &&
                (SensitiveDataRedactor.IsSensitiveKey(property.Name) ||
                 SensitiveDataRedactor.IsEmailKey(property.Name)))
            {
                hasSensitiveProperty = true;
                break;
            }
        }

        if (!hasSensitiveProperty)
        {
            result = null;
            return false;
        }

        var logProperties = new List<LogEventProperty>(properties.Length);
        foreach (PropertyInfo property in properties)
        {
            if (!property.CanRead || property.GetIndexParameters().Length > 0)
            {
                continue;
            }

            if (SensitiveDataRedactor.IsSensitiveKey(property.Name))
            {
                logProperties.Add(new LogEventProperty(
                    property.Name,
                    new ScalarValue(SensitiveDataRedactor.RedactedPlaceholder)));
                continue;
            }

            object? rawValue = ReadPropertySafely(property, value);

            if (SensitiveDataRedactor.IsEmailKey(property.Name))
            {
                string masked = SensitiveDataRedactor.MaskEmail(rawValue?.ToString());
                logProperties.Add(new LogEventProperty(property.Name, new ScalarValue(masked)));
                continue;
            }

            LogEventPropertyValue propertyValue = propertyValueFactory.CreatePropertyValue(
                rawValue,
                destructureObjects: true);
            logProperties.Add(new LogEventProperty(property.Name, propertyValue));
        }

        result = new StructureValue(logProperties, type.Name);
        return true;
    }

    private static object? ReadPropertySafely(PropertyInfo property, object instance)
    {
        try
        {
            return property.GetValue(instance);
        }
        catch (TargetInvocationException)
        {
            return SensitiveDataRedactor.RedactedPlaceholder;
        }
    }
}
