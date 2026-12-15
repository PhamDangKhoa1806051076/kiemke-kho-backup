import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

class M08ChatbotScreen extends StatefulWidget {
  const M08ChatbotScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<M08ChatbotScreen> createState() => _M08ChatbotScreenState();
}

class _M08ChatbotScreenState extends State<M08ChatbotScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final List<ChatBubbleData> _messages = <ChatBubbleData>[
    const ChatBubbleData(
      isUser: false,
      text:
          'Xin chào An 👋 Mình có thể hướng dẫn quy trình kiểm kê, xử lý mã mờ/rách, hàng lỗi, thừa/thiếu và quy trình duyệt chênh lệch.',
    ),
    const ChatBubbleData(
      isUser: true,
      text: 'Mã vạch bị mờ, quét mãi không nhận thì làm sao?',
    ),
    const ChatBubbleData(
      isUser: false,
      text:
          'Bạn làm theo 3 bước:\n1. Lau sạch tem, bật đèn flash và giữ máy cách mã 10–15 cm.\n2. Nếu vẫn lỗi, chọn “Nhập mã tay” và gõ mã SKU in trên tem.\n3. Đánh dấu “Tem hỏng” để quản lý in lại tem sau phiên.',
      sourceCitation: 'Nguồn: SOP-KK-03, mục 4.2',
      showFeedback: true,
    ),
  ];

  void _sendPrompt(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;

    String reply =
        'Theo SOP-KK-01: Bạn chọn phiên kiểm kê được phân công, quét từng kệ và bấm “Lưu & quét tiếp”. Mọi thao tác đều được lưu vết.';
    String source = 'Nguồn: SOP-KK-01, mục 2.1';

    if (trimmed.contains('lỗi') || trimmed.contains('hỏng')) {
      reply =
          'Khi phát hiện hàng lỗi/hỏng: Tại màn hình nhập số lượng (M05), bấm nút “Hàng lỗi” để tách riêng ghi nhận và báo Quản lý kho xử lý.';
      source = 'Nguồn: SOP-KK-03, mục 5.1';
    } else if (trimmed.contains('trùng')) {
      reply =
          'Khi hệ thống cảnh báo quét trùng (M06): Chọn “Cộng dồn” nếu hàng nằm ở vị trí khác trong cùng kệ, hoặc “Kiểm lại” nếu đếm lại toàn bộ.';
      source = 'Nguồn: HDSD App Mobile, mục 3.4';
    } else if (trimmed.contains('duyệt') || trimmed.contains('chênh lệch')) {
      reply =
          'Quy trình duyệt chênh lệch: Nhân viên nộp phiên → Quản lý kho đối chiếu Khớp/Thừa/Thiếu trên Web → Nhập lý do bắt buộc ≥ 20 ký tự để phê duyệt.';
      source = 'Nguồn: SOP-KK-05, mục 1.2';
    }

    setState(() {
      _messages.add(ChatBubbleData(isUser: true, text: trimmed));
      _messages.add(
        ChatBubbleData(
          isUser: false,
          text: reply,
          sourceCitation: source,
          showFeedback: true,
        ),
      );
      _inputCtrl.clear();
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            child: ListView(
              padding: const EdgeInsets.all(16),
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
                const Center(
                  child: Text(
                    'Hôm nay · 10:55',
                    style: TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final ChatBubbleData msg in _messages) ...<Widget>[
                  Align(
                    alignment: msg.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 290),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? Ql17mColors.primary
                            : Ql17mColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: msg.isUser
                            ? null
                            : Border.all(color: Ql17mColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            msg.text,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.45,
                              color: msg.isUser
                                  ? Colors.white
                                  : Ql17mColors.textPrimary,
                            ),
                          ),
                          if (msg.sourceCitation != null) ...<Widget>[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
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
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <String>[
                    'Hàng bị lỗi/hỏng?',
                    'Quét trùng xử lý sao?',
                    'Quy trình duyệt chênh lệch',
                  ].map((String label) {
                    return ActionChip(
                      onPressed: () => _sendPrompt(label),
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
                  }).toList(),
                ),
              ],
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
                      onSubmitted: _sendPrompt,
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
                      onPressed: () => _sendPrompt(_inputCtrl.text),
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
