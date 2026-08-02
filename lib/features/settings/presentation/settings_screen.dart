import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:app_links/app_links.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/chat/domain/ai_provider.dart';
import '../../../providers/ai_settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _modelController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _apiKeyController = TextEditingController();
  AiProviderType _provider = AiProviderType.llamaCloud;
  bool _obscureKey = true;
  bool _initialized = false;
  bool _isAuthenticating = false;

  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  String? _currentCodeVerifier;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      if (uri.scheme == 'aipdfreader' && uri.host == 'auth') {
        final code = uri.queryParameters['code'];
        if (code != null && _currentCodeVerifier != null) {
          _exchangeCodeForApiKey(code, _currentCodeVerifier!);
        }
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _modelController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  String _generateCodeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => random.nextInt(256));
    return base64UrlEncode(values).replaceAll('=', '');
  }

  String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  Future<void> _startOpenRouterAuth() async {
    _currentCodeVerifier = _generateCodeVerifier();
    final challenge = _generateCodeChallenge(_currentCodeVerifier!);
    final authUrl = Uri.parse(
      'https://openrouter.ai/auth?callback_url=aipdfreader://auth&code_challenge=$challenge&code_challenge_method=S256',
    );
    if (await canLaunchUrl(authUrl)) {
      await launchUrl(authUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _exchangeCodeForApiKey(String code, String verifier) async {
    setState(() => _isAuthenticating = true);
    try {
      final response = await Dio().post<Map<String, dynamic>>(
        'https://openrouter.ai/api/v1/auth/keys',
        data: {
          'code': code,
          'code_verifier': verifier,
          'code_challenge_method': 'S256',
        },
      );
      final key = response.data?['key'] as String?;
      if (key != null && mounted) {
        _apiKeyController.text = key;
        await _save();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully authenticated with OpenRouter!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Authentication failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  void _fill(AiSettings settings) {
    if (_initialized) return;
    _initialized = true;
    _provider = settings.provider;
    _modelController.text = settings.model;
    _baseUrlController.text = settings.baseUrl;
    _apiKeyController.text = settings.apiKey;
  }

  void _selectProvider(AiProviderType provider) async {
    setState(() {
      _provider = provider;
      _baseUrlController.text = provider.defaultBaseUrl;
      _modelController.text = provider.defaultModel;
      _apiKeyController.text = ''; // Clear temporarily while loading
    });
    
    // Load saved settings for this specific provider
    final settings = await ref.read(aiSettingsProvider.notifier).loadForProvider(provider);
    if (!mounted || _provider != provider) return;
    
    setState(() {
      _baseUrlController.text = settings.baseUrl;
      _modelController.text = settings.model;
      _apiKeyController.text = settings.apiKey;
    });
  }

  Future<void> _save() async {
    await ref
        .read(aiSettingsProvider.notifier)
        .save(
          AiSettings(
            provider: _provider,
            model: _modelController.text,
            baseUrl: _baseUrlController.text,
            apiKey: _apiKeyController.text,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('Settings saved successfully'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(aiSettingsProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text('Could not load settings: $error')),
        data: (value) {
          _fill(value);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ─── Provider Selection Header ───
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.cloud_rounded, color: cs.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Provider',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Choose your LLM service',
                        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── Provider Cards Grid ───
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  for (final p in AiProviderType.values)
                    _ProviderCard(
                      providerType: p,
                      selected: _provider == p,
                      onTap: () => _selectProvider(p),
                    ),
                ],
              ),

              const SizedBox(height: 24),

              // ─── Model Configuration ───
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.tune_rounded, color: cs.secondary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Model Configuration',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _modelController,
                decoration: InputDecoration(
                  labelText: 'Model name',
                  hintText: _provider.defaultModel,
                  prefixIcon: const Icon(Icons.model_training_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _baseUrlController,
                decoration: const InputDecoration(
                  labelText: 'API base URL',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _apiKeyController,
                obscureText: _obscureKey,
                decoration: InputDecoration(
                  labelText: 'API key',
                  helperText: 'Stored securely on this device',
                  prefixIcon: const Icon(Icons.key_rounded),
                  suffixIcon: IconButton(
                    tooltip: _obscureKey ? 'Show API key' : 'Hide API key',
                    onPressed: () => setState(() => _obscureKey = !_obscureKey),
                    icon: Icon(
                      _obscureKey ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    ),
                  ),
                ),
              ),
              if (_provider == AiProviderType.openRouter)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: FilledButton.tonalIcon(
                    onPressed: _isAuthenticating ? null : _startOpenRouterAuth,
                    icon: _isAuthenticating 
                        ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                        : const Icon(Icons.login_rounded),
                    label: Text(_isAuthenticating ? 'Authenticating...' : 'Login to OpenRouter (Google)'),
                  ),
                )
              else if (_provider.defaultApiKeyUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () async {
                        final url = Uri.parse(_provider.defaultApiKeyUrl);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        } else {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open the link.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text('Get ${_provider.label} API Key'),
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // ─── Save Button ───
              FilledButton.icon(
                onPressed: settings.isLoading ? null : _save,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save Settings'),
              ),

              const SizedBox(height: 16),

              // ─── Info Card ───
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: cs.primary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'All AI requests are sent directly from this device to the selected provider. No data passes through our servers.',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Provider Selection Card ───
class _ProviderCard extends StatelessWidget {
  final AiProviderType providerType;
  final bool selected;
  final VoidCallback onTap;

  const _ProviderCard({
    required this.providerType,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? cs.primaryContainer : cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(
                    providerType.icon,
                    size: 18,
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                  ),
                  const Spacer(),
                  if (selected)
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check, size: 12, color: cs.onPrimary),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                providerType.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: selected ? cs.onPrimaryContainer : cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                providerType.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: selected ? cs.onPrimaryContainer.withValues(alpha: 0.7) : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
