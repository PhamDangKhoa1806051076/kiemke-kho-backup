import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

class M08ChatbotScreen extends StatefulWidget {
  const M08ChatbotScreen({
    super.key,
    required this.messages,
    required this.onSendPrompt,
    required this.onBack,
  });

  final List<ChatBubbleData> messages;
  final ValueChanged<String> onSendPrompt;
  final VoidCallback onBack;

  @override
  State<M08ChatbotScreen> createState() => _M08ChatbotScreenState();
}

class _M08ChatbotScreenState extends State<M08ChatbotScreen> {
  static const List<String> _suggestions = <String>[
    'Hàng bị lỗi/hỏng?',
    'Quét trùng xử lý sao?',
    'Quy trình duyệt chênh lệch',
  ];

  final TextEditingController _inputCtrl = TextEditingController();

  void _submit(String text) {
    if (text.trim().isEmpty) return;
    widget.onSendPrompt(text);
    _inputCtrl.clear();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int itemCount = widget.messages.length + 2;

    return Scaffold(
      backgroundColor: Ql17mColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Ql17mColors.aiPurpleBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                color: Ql17mColors.aiPurple,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Trợ lý AI Kiểm kê',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Ql17mColors.textPrimary,
                    ),
                  ),
                  Text(
                    '● Trực tuyến 24/7',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.matchGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: itemCount,
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return const _ChatHeaderBanner();
                }
                if (index == itemCount - 1) {
                  return _QuickSuggestions(
                    suggestions: _suggestions,
                    onTap: _submit,
                  );
                }
                final ChatBubbleData msg = widget.messages[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RepaintBoundary(child: _ChatMessageBubble(msg: msg)),
                );
              },
            ),
          ),
          Container(
            color: Ql17mColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      onSubmitted: _submit,
                      decoration: InputDecoration(
                        hintText: 'Nhập câu hỏi về kiểm kê…',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Ql17mColors.textMuted,
                        ),
                        filled: true,
                        fillColor: Ql17mColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => _submit(_inputCtrl.text),
                      style: FilledButton.styleFrom(
                        backgroundColor: Ql17mColors.primary,
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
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
}

class _ChatHeaderBanner extends StatelessWidget {
  const _ChatHeaderBanner();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Ql17mColors.aiPurpleBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: <Widget>[
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: Ql17mColors.aiPurple,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Chỉ trả lời về quy trình kiểm kê & cách dùng app. Thông tin cá nhân được che trước khi gửi AI.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: Ql17mColors.aiPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Hôm nay · 10:55',
          style: TextStyle(fontSize: 12, color: Ql17mColors.textMuted),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({required this.msg});

  final ChatBubbleData msg;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: msg.isUser ? Ql17mColors.primary : Ql17mColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: msg.isUser ? null : Border.all(color: Ql17mColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              msg.text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: msg.isUser ? Colors.white : Ql17mColors.textPrimary,
              ),
            ),
            if (msg.sourceCitation != null) ...<Widget>[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Ql17mColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.description_outlined,
                      size: 12,
                      color: Ql17mColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        msg.sourceCitation!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Ql17mColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (msg.showFeedback) ...<Widget>[
              const SizedBox(height: 8),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '👍 Hữu ích',
                    style: TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textSecondary,
                    ),
                  ),
                  SizedBox(width: 14),
                  Text(
                    '👎 Chưa đúng',
                    style: TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickSuggestions extends StatelessWidget {
  const _QuickSuggestions({required this.suggestions, required this.onTap});

  final List<String> suggestions;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: suggestions.map((String label) {
        return ActionChip(
          onPressed: () => onTap(label),
          backgroundColor: Ql17mColors.surface,
          side: const BorderSide(color: Ql17mColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Ql17mColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}
