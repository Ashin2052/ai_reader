import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../features/chat/domain/ai_provider.dart';

class AiSettings {
  final AiProviderType provider;
  final String model;
  final String baseUrl;
  final String apiKey;

  const AiSettings({
    this.provider = AiProviderType.llamaCloud,
    this.model = 'llama-cloud-llm',
    this.baseUrl = 'https://api.llamacloud.com/v1',
    this.apiKey = 'llx-B62NudsrCSLN0IMuKOs28DbIiOSqRkHvP16MIbfMjaUweTYK',
  });

  AiSettings copyWith({
    AiProviderType? provider,
    String? model,
    String? baseUrl,
    String? apiKey,
  }) {
    return AiSettings(
      provider: provider ?? this.provider,
      model: model ?? this.model,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
    );
  }
}

final aiSettingsProvider =
    AsyncNotifierProvider<AiSettingsController, AiSettings>(
      AiSettingsController.new,
    );

class AiSettingsController extends AsyncNotifier<AiSettings> {
  static const _providerKey = 'ai_provider';
  static const _modelKey = 'ai_model';
  static const _baseUrlKey = 'ai_base_url';
  static const _apiKeyKey = 'ai_api_key';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<AiSettings> build() async {
    final providerName = await _storage.read(key: _providerKey);
    final provider = AiProviderType.values
        .where((value) => value.name == providerName)
        .firstOrNull ?? AiProviderType.llamaCloud;
    return loadForProvider(provider);
  }

  Future<AiSettings> loadForProvider(AiProviderType provider) async {
    final prefix = provider.name;
    return AiSettings(
      provider: provider,
      model: await _storage.read(key: '${prefix}_$_modelKey') ?? provider.defaultModel,
      baseUrl: await _storage.read(key: '${prefix}_$_baseUrlKey') ?? provider.defaultBaseUrl,
      apiKey: await _storage.read(key: '${prefix}_$_apiKeyKey') ?? (provider == AiProviderType.llamaCloud ? 'llx-B62NudsrCSLN0IMuKOs28DbIiOSqRkHvP16MIbfMjaUweTYK' : ''),
    );
  }

  Future<void> save(AiSettings settings) async {
    state = const AsyncLoading();
    final prefix = settings.provider.name;
    await _storage.write(key: _providerKey, value: prefix);
    await _storage.write(key: '${prefix}_$_modelKey', value: settings.model.trim());
    await _storage.write(key: '${prefix}_$_baseUrlKey', value: settings.baseUrl.trim());
    await _storage.write(key: '${prefix}_$_apiKeyKey', value: settings.apiKey.trim());
    state = AsyncData(
      settings.copyWith(
        provider: settings.provider,
        model: settings.model.trim(),
        baseUrl: settings.baseUrl.trim(),
        apiKey: settings.apiKey.trim(),
      ),
    );
  }
}

extension on Iterable<AiProviderType> {
  AiProviderType? get firstOrNull => isEmpty ? null : first;
}
