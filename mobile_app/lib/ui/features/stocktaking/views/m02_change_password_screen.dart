import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';

class M02ChangePasswordScreen extends StatefulWidget {
  const M02ChangePasswordScreen({
    super.key,
    required this.onBack,
    required this.onUpdated,
  });

  final VoidCallback onBack;
  final VoidCallback onUpdated;

  @override
  State<M02ChangePasswordScreen> createState() =>
      _M02ChangePasswordScreenState();
}

class _M02ChangePasswordScreenState extends State<M02ChangePasswordScreen> {
  static final RegExp _upperCaseRegex = RegExp('[A-Z]');
  static final RegExp _lowerCaseRegex = RegExp('[a-z]');
  static final RegExp _digitRegex = RegExp('[0-9]');

  final TextEditingController _currentCtrl = TextEditingController(
    text: '••••••••',
  );
  final TextEditingController _newCtrl = TextEditingController(
    text: 'KhoTanBinh1',
  );
  final TextEditingController _confirmCtrl = TextEditingController(
    text: 'KhoTanBinh1',
  );
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String pwd = _newCtrl.text;
    final bool hasMinLength = pwd.length >= 8;
    final bool hasMixedCase =
        pwd.contains(_upperCaseRegex) && pwd.contains(_lowerCaseRegex);
    final bool hasDigit = pwd.contains(_digitRegex);
    final bool differsFromOld = pwd != _currentCtrl.text && pwd.isNotEmpty;

    return Scaffold(
      backgroundColor: Ql17mColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Đổi mật khẩu',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Ql17mColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Ql17mColors.surplusBlueBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: <Widget>[
                        Icon(
                          Icons.shield_outlined,
                          color: Ql17mColors.surplusBlue,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Lần đăng nhập đầu tiên: vui lòng đổi mật khẩu được cấp để bảo vệ tài khoản.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Ql17mColors.surplusBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _PasswordField(
                    label: 'Mật khẩu hiện tại',
                    controller: _currentCtrl,
                    obscure: _obscureCurrent,
                    focusedStyle: false,
                    onToggleObscure: () {
                      setState(() {
                        _obscureCurrent = !_obscureCurrent;
                      });
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  _PasswordField(
                    label: 'Mật khẩu mới',
                    controller: _newCtrl,
                    obscure: _obscureNew,
                    focusedStyle: true,
                    onToggleObscure: () {
                      setState(() {
                        _obscureNew = !_obscureNew;
                      });
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  _PasswordField(
                    label: 'Nhập lại mật khẩu mới',
                    controller: _confirmCtrl,
                    obscure: _obscureConfirm,
                    focusedStyle: false,
                    onToggleObscure: () {
                      setState(() {
                        _obscureConfirm = !_obscureConfirm;
                      });
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Ql17mColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Ql17mColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Yêu cầu mật khẩu',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Ql17mColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _RequirementRow(
                          met: hasMinLength,
                          text: 'Tối thiểu 8 ký tự',
                        ),
                        const SizedBox(height: 8),
                        _RequirementRow(
                          met: hasMixedCase,
                          text: 'Có chữ hoa và chữ thường',
                        ),
                        const SizedBox(height: 8),
                        _RequirementRow(
                          met: hasDigit,
                          text: 'Có ít nhất 1 chữ số',
                        ),
                        const SizedBox(height: 8),
                        _RequirementRow(
                          met: differsFromOld,
                          text: 'Khác mật khẩu cũ',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Đã gửi mã OTP đặt lại mật khẩu qua email.',
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Ql17mColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Ql17mColors.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Ql17mColors.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.mail_outline_rounded,
                              color: Ql17mColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Quên mật khẩu?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Ql17mColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Nhận mã OTP qua email để đặt lại',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Ql17mColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Ql17mColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: Ql17mColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: widget.onUpdated,
                  style: FilledButton.styleFrom(
                    backgroundColor: Ql17mColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, color: Colors.white),
                  label: const Text(
                    'Cập nhật mật khẩu',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.controller,
    required this.obscure,
    required this.focusedStyle,
    required this.onToggleObscure,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool obscure;
  final bool focusedStyle;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Ql17mColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.lock_outline_rounded,
              color: focusedStyle ? Ql17mColors.primary : Ql17mColors.textMuted,
            ),
            suffixIcon: IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Ql17mColors.textSecondary,
              ),
            ),
            filled: true,
            fillColor: Ql17mColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: focusedStyle ? Ql17mColors.primary : Ql17mColors.border,
                width: focusedStyle ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Ql17mColors.primary,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.met, required this.text});

  final bool met;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: met ? Ql17mColors.matchGreenBg : Ql17mColors.background,
            shape: BoxShape.circle,
          ),
          child: Icon(
            met ? Icons.check_rounded : Icons.remove_rounded,
            size: 12,
            color: met ? Ql17mColors.matchGreen : Ql17mColors.textMuted,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: met ? Ql17mColors.textPrimary : Ql17mColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
