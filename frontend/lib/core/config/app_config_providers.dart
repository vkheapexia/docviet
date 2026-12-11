import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_config_providers.g.dart';

@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => AppEnv.fromEnvironment();

@Riverpod(keepAlive: true)
FeatureFlags featureFlags(Ref ref) => ref.watch(appEnvProvider).features;
