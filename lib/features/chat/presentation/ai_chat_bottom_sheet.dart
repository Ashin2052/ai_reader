import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../models/book.dart';
import '../../../models/conversation.dart';
import '../../../providers/ai_settings_provider.dart';
import '../../../providers/conversation_provider.dart';
import '../domain/ai_provider.dart';

class AiChatBottomSheet extends ConsumerStatefulWidget {
  final PdfDocument? document;
  final int pageNumber;
  final int bookId;
  final ValueChanged<int>? onPageChangeRequest;

  const AiChatBottomSheet({
    super.key,
    this.document,
    this.pageNumber = 0,
    this.bookId = 0,
    this.onPageChangeRequest,
  });

  @override
  ConsumerState<AiChatBottomSheet> createState() => _AiChatBottomSheetState();
}

class _AiChatBottomSheetState extends ConsumerState<AiChatBottomSheet>
    with SingleTickerProviderStateMixin {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  List<AiMessage> _messages = [];
  bool _isSending = false;
  bool _showHistory = false;
  List<Conversation> _history = [];
  bool _historyLoaded = false;
  late TabController _tabController;
  int _currentPage = 0;
  String _currentContext = '';

  @override
  void initState() {
    super.initState();
    _currentPage = widget.pageNumber;
    _tabController = TabController(length: 2, vsync: this);
    _loadHistory().then((_) {
      if (widget.document != null && _currentPage > 0) {
        _extractTextAndInitSession();
      }
    });
  }

  Future<void> _extractTextAndInitSession() async {
    setState(() => _isSending = true);
    try {
      final page = widget.document!.pages[_currentPage - 1];
      final text = await page.loadText();
      _currentContext = text?.fullText ?? '';
    } catch (_) {
      _currentContext = 'Could not extract text from this page.';
    }
    if (mounted) {
      _initSession();
      setState(() => _isSending = false);
    }
  }

  Future<void> _changePage(int newPage) async {
    if (newPage < 1 || newPage > (widget.document?.pages.length ?? 0)) return;
    if (_messages.isNotEmpty && _messages.length > 1) {
      await _saveSession();
    }
    setState(() {
      _currentPage = newPage;
      _messages.clear();
      _showHistory = false;
    });
    widget.onPageChangeRequest?.call(newPage);
    _extractTextAndInitSession();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    if (widget.bookId == 0) return;
    final repo = ref.read(conversationRepositoryProvider);
    final history = await repo.getConversationsForBook(widget.bookId);
    if (!mounted) return;
    setState(() {
      _history = history;
      _historyLoaded = true;
    });
  }

  void _initSession() {
    final systemMsg = AiMessage(
      role: 'system',
      content:
          'You are a helpful AI reading assistant. The user is currently reading page $_currentPage. Use the following page context to answer questions. Be concise and helpful.\n\n--- PAGE CONTENT ---\n$_currentContext\n--- END ---',
    );
    _messages = [
      systemMsg,
      const AiMessage(
        role: 'user',
        content: 'What are the key takeaways from this page?',
      ),
    ];
    _send(autoSend: true);
  }

  void _restoreSession(Conversation conv) {
    try {
      final restored = conv.messagesJson.map((s) {
        final e = jsonDecode(s) as Map<String, dynamic>;
        return AiMessage(role: e['role'] as String, content: e['content'] as String);
      }).toList();
      setState(() {
        _messages = restored;
        _showHistory = false;
        _tabController.animateTo(0);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {
      _showError('Could not restore this session.');
    }
  }

  Future<void> _saveSession() async {
    if (widget.bookId == 0 || _messages.isEmpty) return;
    final displayMsgs = _messages.where((m) => m.role != 'system').toList();
    if (displayMsgs.isEmpty) return;

    final repo = ref.read(conversationRepositoryProvider);
    final conv = Conversation()
      ..messagesJson = _messages
          .map((m) => jsonEncode({'role': m.role, 'content': m.content}))
          .toList()
      ..title = 'Page $_currentPage — ${_firstUserMessage()}'
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
    conv.book.value = Book()..id = widget.bookId;
    await repo.saveConversation(conv);
    await repo.pruneOldConversations(widget.bookId, keep: 5);
  }

  String _firstUserMessage() {
    for (final m in _messages) {
      if (m.role == 'user') return m.content.substring(0, m.content.length.clamp(0, 40));
    }
    return 'Chat';
  }

  Future<void> _send({bool autoSend = false}) async {
    final text = autoSend ? _messages.last.content : _inputController.text.trim();
    if (!autoSend) {
      if (text.isEmpty || _isSending) return;
      _inputController.clear();
      setState(() {
        _messages.add(AiMessage(role: 'user', content: text));
        _isSending = true;
      });
    } else {
      setState(() => _isSending = true);
    }
    _scrollToBottom();

    final settings = ref.read(aiSettingsProvider).asData?.value;
    if (settings == null || settings.apiKey.isEmpty) {
      setState(() => _isSending = false);
      _showError('Configure an API key in Settings to use AI features.');
      return;
    }

    try {
      final provider = OpenAiCompatibleProvider(
        apiKey: settings.apiKey,
        model: settings.model,
        baseUrl: settings.baseUrl,
      );
      final response = await provider.chat(messages: List.unmodifiable(_messages));
      if (!mounted) return;
      setState(() => _messages.add(response));
      // Auto-save after each assistant response
      unawaited(_saveSession());
    } on AiProviderException catch (error) {
      if (mounted) _showError(error.message);
    } catch (_) {
      if (mounted) _showError('Could not reach the AI provider. Check your connection and settings.');
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
        _scrollToBottom();
      }
    }
  }

  void _sendQuickAction(String prompt) {
    _inputController.text = prompt;
    _send();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final displayMessages = _messages.where((m) => m.role != 'system').toList();

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        children: [
          // ─── Handle Bar ───
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // ─── Header ───
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (_currentPage > 0)
                        Row(
                          children: [
                            Text('Page $_currentPage', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                            if (widget.document != null) ...[
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _currentPage > 1 ? () => _changePage(_currentPage - 1) : null,
                                child: Icon(Icons.chevron_left_rounded, size: 18, color: _currentPage > 1 ? cs.primary : cs.onSurfaceVariant.withValues(alpha: 0.3)),
                              ),
                              InkWell(
                                onTap: _currentPage < widget.document!.pages.length ? () => _changePage(_currentPage + 1) : null,
                                child: Icon(Icons.chevron_right_rounded, size: 18, color: _currentPage < widget.document!.pages.length ? cs.primary : cs.onSurfaceVariant.withValues(alpha: 0.3)),
                              ),
                            ]
                          ],
                        ),
                    ],
                  ),
                ),
                // History toggle button
                if (widget.bookId > 0)
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: Icon(
                          _showHistory ? Icons.chat_rounded : Icons.history_rounded,
                          color: _showHistory ? cs.primary : null,
                        ),
                        tooltip: _showHistory ? 'Back to chat' : 'Chat history',
                        onPressed: () => setState(() => _showHistory = !_showHistory),
                        style: IconButton.styleFrom(backgroundColor: cs.surfaceContainerHigh),
                      ),
                      if (_history.isNotEmpty && !_showHistory)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(backgroundColor: cs.surfaceContainerHigh),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.3)),

          if (_isSending)
            LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: cs.surfaceContainerHighest,
            ),

          // ─── Content: Chat or History ───
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (_showHistory) return;
                // Swipe left -> Next Page
                if (details.primaryVelocity != null && details.primaryVelocity! < -300) {
                  if (_currentPage < (widget.document?.pages.length ?? 0)) {
                    _changePage(_currentPage + 1);
                  }
                }
                // Swipe right -> Previous Page
                else if (details.primaryVelocity != null && details.primaryVelocity! > 300) {
                  if (_currentPage > 1) {
                    _changePage(_currentPage - 1);
                  }
                }
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _showHistory
                    ? _buildHistoryPanel(cs)
                    : _buildChatPanel(cs, displayMessages),
              ),
            ),
          ),

          // ─── Quick Actions (chat only) ───
          if (!_isSending && !_showHistory)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2))),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _QuickAction(icon: Icons.summarize_rounded, label: 'Summarize', color: cs.primary,
                      onTap: () => _sendQuickAction('Summarize this page with the key takeaways in bullet points.')),
                    const SizedBox(width: 8),
                    _QuickAction(icon: Icons.lightbulb_rounded, label: 'Simplify', color: Colors.amber.shade700,
                      onTap: () => _sendQuickAction('Explain the concepts on this page in very simple, easy-to-understand terms.')),
                    const SizedBox(width: 8),
                    _QuickAction(icon: Icons.abc_rounded, label: 'Key Terms', color: Colors.teal,
                      onTap: () => _sendQuickAction('Extract the key terms or important vocabulary from this page and briefly define them.')),
                    const SizedBox(width: 8),
                    _QuickAction(icon: Icons.quiz_rounded, label: 'Quiz Me', color: Colors.deepOrange,
                      onTap: () => _sendQuickAction('Create 3 quiz questions based on this page to test my understanding. Include answers.')),
                    const SizedBox(width: 8),
                    _QuickAction(icon: Icons.translate_rounded, label: 'Translate', color: Colors.indigo,
                      onTap: () => _sendQuickAction('Translate the main content of this page to Nepali.')),
                  ],
                ),
              ),
            ),

          // ─── Input Bar (chat only) ───
          if (!_showHistory)
            SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: 'Ask about this page…',
                          filled: true,
                          fillColor: cs.surfaceContainerHigh,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [cs.primary, cs.tertiary]),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: IconButton(
                        tooltip: 'Send message',
                        onPressed: _isSending ? null : () => _send(),
                        icon: Icon(Icons.send_rounded, color: cs.onPrimary, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChatPanel(ColorScheme cs, List<AiMessage> displayMessages) {
    return displayMessages.isEmpty
        ? Center(
            key: const ValueKey('empty_chat'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 40, color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                Text('Ask anything about this page', style: TextStyle(color: cs.onSurfaceVariant)),
              ],
            ),
          )
        : ListView.builder(
            key: const ValueKey('chat_list'),
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: displayMessages.length,
            itemBuilder: (context, index) {
              final message = displayMessages[index];
              final isUser = message.role == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser ? cs.primary : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                  ),
                  child: SelectableText(
                    message.content,
                    style: TextStyle(color: isUser ? cs.onPrimary : cs.onSurface, height: 1.4),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildHistoryPanel(ColorScheme cs) {
    if (!_historyLoaded) {
      return const Center(key: ValueKey('history_loading'), child: CircularProgressIndicator());
    }
    if (_history.isEmpty) {
      return Center(
        key: const ValueKey('history_empty'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 44, color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text('No previous conversations', style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text('Start chatting to build history', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
          ],
        ),
      );
    }

    return Column(
      key: const ValueKey('history_list'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: cs.primary),
              const SizedBox(width: 6),
              Text(
                'Last ${_history.length} conversations',
                style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary, fontSize: 13),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: _history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final conv = _history[index];
              final isFirst = index == 0;
              return _HistoryCard(
                conversation: conv,
                isLatest: isFirst,
                onRestore: () => _restoreSession(conv),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── History Card ───
class _HistoryCard extends StatelessWidget {
  final Conversation conversation;
  final bool isLatest;
  final VoidCallback onRestore;

  const _HistoryCard({
    required this.conversation,
    required this.isLatest,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final timeAgo = _timeAgo(conversation.updatedAt);
    final messages = conversation.messagesJson.map((s) {
      try { return jsonDecode(s) as Map<String, dynamic>; } catch (_) { return <String, dynamic>{}; }
    }).where((m) => m.isNotEmpty).toList();
    final displayMsgs = messages.where((m) => m['role'] != 'system').toList();
    final preview = displayMsgs.isNotEmpty ? (displayMsgs.last['content'] as String? ?? '') : '';

    return Card(
      elevation: isLatest ? 2 : 0,
      color: isLatest ? cs.primaryContainer.withValues(alpha: 0.5) : cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isLatest
            ? BorderSide(color: cs.primary.withValues(alpha: 0.4), width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onRestore,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (isLatest) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Latest',
                        style: TextStyle(color: cs.onPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  Text(timeAgo, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  preview,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12, height: 1.4),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.message_outlined, size: 13, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    '${displayMsgs.length} messages',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                  ),
                  const Spacer(),
                  Text(
                    'Tap to restore',
                    style: TextStyle(color: cs.primary, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.arrow_forward_ios_rounded, size: 10, color: cs.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}';
  }
}

// ─── Quick Action Chip ───
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
void unawaited(Future<void> future) {}
