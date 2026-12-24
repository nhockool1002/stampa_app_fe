import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api/api_client.dart';
import '../../data/providers.dart';

import '../../core/byte_limit.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';

/// Apple / Google / mã OTP qua Email: tạm ẩn, bật lại bằng `--dart-define=STAMPA_ALT_LOGIN=true` khi backend sẵn sàng.
const _altLogin = bool.fromEnvironment('STAMPA_ALT_LOGIN');

/// SCR-02 — Đăng nhập / Tạo Hộ chiếu bằng tài khoản thường (AUTH_LOGIN_PASSWORD, AUTH_REGISTER).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String? _busy; // 'apple' | 'google'

  Future<void> _signIn(String provider) async {
    if (ref.read(useApiProvider)) {
      // AUTH_LOGIN_APPLE / AUTH_LOGIN_GOOGLE cần identity token từ SDK của Apple / Google (chưa cấu hình client ID).
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Đăng nhập ${provider == 'apple' ? 'Apple' : 'Google'} sẽ mở khi cấu hình xong OAuth client. Tạm thời dùng Email nhé.')));
      return;
    }
    setState(() => _busy = provider);
    await Future<void>.delayed(const Duration(milliseconds: 600)); // giả lập OAuth
    if (!mounted) return;
    setState(() => _busy = null);
    context.go('/passport');
  }

  Future<void> _account({required bool register}) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AccountSheet(register: register),
    );
    if (ok == true && mounted) context.go('/passport');
  }

  Future<void> _email() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _EmailSheet(),
    );
    if (ok == true && mounted) context.go('/passport');
  }

  void _policy() => showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const _PolicySheet());

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final dark = context.isDark;
    // Apple HIG: nền trắng chữ đen ở Dark, nền đen chữ trắng ở Light.
    final appleBg = dark ? Colors.white : Colors.black;
    final appleFg = dark ? Colors.black : Colors.white;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Space.screen),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(children: [
                const SizedBox(height: Space.xxxl * 2),
                // Logo dọc
                Semantics(
                  label: 'Stampa — Your E-Passport Memories',
                  header: true,
                  child: ExcludeSemantics(
                    child: Column(children: [
                      CustomPaint(size: const Size.square(112), painter: _StampLogoPainter(ink: c.brandAccent, ring: c.borderSubtle)),
                      const SizedBox(height: Space.xl),
                      Text('Stampa', style: context.tt.displayMedium),
                      const SizedBox(height: Space.xs),
                      Text('Your E-Passport Memories', style: context.tt.labelMedium?.copyWith(color: c.textSecondary, letterSpacing: 1.2)),
                    ]),
                  ),
                ),
                const SizedBox(height: Space.xxl),
                Text('Tạo cuốn hộ chiếu số để đồng bộ hành trình và con dấu trên mọi thiết bị.',
                    textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: c.textSecondary)),
                const SizedBox(height: Space.xxxl),
                _AuthButton(
                  label: 'Đăng nhập',
                  icon: const Icon(Icons.login, color: Color(0xFFF2F2EE), size: 22),
                  background: StampaColors.forestStamp,
                  foreground: const Color(0xFFF2F2EE),
                  onPressed: _busy == null ? () => _account(register: false) : null,
                ),
                const SizedBox(height: Space.md),
                _AuthButton(
                  label: 'Tạo tài khoản',
                  icon: Icon(Icons.person_add_alt_1_outlined, color: c.textPrimary, size: 22),
                  background: c.surfaceElevated,
                  foreground: c.textPrimary,
                  border: c.borderSubtle,
                  onPressed: _busy == null ? () => _account(register: true) : null,
                ),
                if (_altLogin) ...[
                  const SizedBox(height: Space.md),
                  // Apple đứng đầu
                  _AuthButton(
                    label: 'Tiếp tục với Apple',
                    icon: Icon(Icons.apple, color: appleFg, size: 22),
                    background: appleBg,
                    foreground: appleFg,
                    busy: _busy == 'apple',
                    onPressed: _busy == null ? () => _signIn('apple') : null,
                  ),
                  const SizedBox(height: Space.md),
                  _AuthButton(
                    label: 'Tiếp tục với Google',
                    icon: Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c.textPrimary)),
                    background: c.surfaceElevated,
                    foreground: c.textPrimary,
                    border: c.borderSubtle,
                    busy: _busy == 'google',
                    onPressed: _busy == null ? () => _signIn('google') : null,
                  ),
                  const SizedBox(height: Space.md),
                  _AuthButton(
                    label: 'Nhận mã qua Email',
                    icon: Icon(Icons.mail_outline, color: c.textPrimary, size: 22),
                    background: c.surfaceElevated,
                    foreground: c.textPrimary,
                    border: c.borderSubtle,
                    onPressed: _busy == null ? _email : null,
                  ),
                ],
                const SizedBox(height: Space.lg),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: c.brandAccent, minimumSize: const Size(44, 44)),
                  onPressed: _busy == null ? () => context.go('/passport') : null,
                  icon: const Icon(Icons.phone_iphone, size: 18),
                  label: const Text('Trải nghiệm chế độ khách (lưu trên máy)'),
                ),
                const SizedBox(height: Space.xxl),
                // Chính sách dữ liệu vị trí
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.xl),
                  child: Text.rich(
                    TextSpan(
                      style: context.tt.labelMedium?.copyWith(color: c.textSecondary),
                      children: [
                        const TextSpan(text: 'Khi tiếp tục, bạn đồng ý với Điều khoản sử dụng và '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: Semantics(
                            button: true,
                            child: InkWell(
                              onTap: _policy,
                              child: Text('Chính sách dữ liệu vị trí',
                                  style: context.tt.labelMedium?.copyWith(color: c.brandAccent, decoration: TextDecoration.underline, decorationColor: c.brandAccent)),
                            ),
                          ),
                        ),
                        const TextSpan(text: ' (GDPR · PDPA · Nghị định 13/2023/NĐ-CP).'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ]),
            ),
          );
        }),
      ),
    );
  }
}

class _AuthButton extends StatelessWidget {
  const _AuthButton({required this.label, required this.icon, required this.background, required this.foreground, this.border, this.busy = false, this.onPressed});
  final String label;
  final Widget icon;
  final Color background, foreground;
  final Color? border;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null && !busy ? .4 : 1,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: Material(
          color: background,
          shape: StadiumBorder(side: border == null ? BorderSide.none : BorderSide(color: border!)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (busy)
                SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
              else
                SizedBox(width: 24, child: Center(child: icon)),
              const SizedBox(width: Space.md),
              Flexible(
                child: Text(label,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(color: foreground)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Tài khoản thường

class _AccountSheet extends ConsumerStatefulWidget {
  const _AccountSheet({required this.register});
  final bool register;

  @override
  ConsumerState<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<_AccountSheet> {
  late bool _register = widget.register;
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController(); // đăng nhập: tên người dùng hoặc email; đăng ký: tên người dùng
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true, _busy = false, _tried = false;
  String? _error;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _userRe = RegExp(r'^[a-z0-9._]{3,30}$'); // khớp usernameRegex của server

  @override
  void dispose() {
    _login.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switch() => setState(() {
        _register = !_register;
        _tried = false;
        _error = null;
        _password.clear();
      });

  Future<void> _submit() async {
    setState(() {
      _tried = true;
      _error = null;
    });
    if (_busy || !_form.currentState!.validate()) return;
    if (!ref.read(useApiProvider)) return Navigator.of(context).pop(true); // bản demo
    setState(() => _busy = true);
    try {
      final auth = ref.read(authProvider.notifier);
      _register
          ? await auth.register(username: _login.text, email: _email.text, password: _password.text)
          : await auth.loginPassword(_login.text, _password.text);
      TextInput.finishAutofillContext(); // mời hệ điều hành lưu mật khẩu
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      final missing = e.status == 404 || e.status == 405; // server chưa mở /auth/register, /auth/login
      setState(() => _error = missing ? 'Máy chủ chưa hỗ trợ tài khoản thường. Bạn dùng chế độ khách trước nhé.' : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    OutlineInputBorder line(Color color, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: color, width: w));
    InputDecoration deco(String label, IconData icon, {String? helper, Widget? suffix}) => InputDecoration(
          labelText: label,
          helperText: helper,
          errorMaxLines: 2,
          filled: true,
          fillColor: c.surfaceElevated,
          prefixIcon: Icon(icon, color: c.textSecondary),
          suffixIcon: suffix,
          border: line(c.borderSubtle),
          enabledBorder: line(c.borderSubtle),
          focusedBorder: line(c.brandAccent, 1.5),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, MediaQuery.viewInsetsOf(context).bottom + Space.xl),
      child: Form(
        key: _form,
        autovalidateMode: _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
        child: AutofillGroup(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(_register ? 'Tạo tài khoản' : 'Đăng nhập', style: context.tt.headlineMedium),
            if (!ref.watch(useApiProvider)) ...[
              const SizedBox(height: Space.sm),
              Text('Bản demo: thông tin nhập ở đây không được gửi đi.', style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
            ],
            const SizedBox(height: Space.xl),
            TextFormField(
              key: const Key('login'),
              controller: _login,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: _register ? TextInputType.text : TextInputType.emailAddress,
              autofillHints: [_register ? AutofillHints.newUsername : AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: deco(_register ? 'Tên người dùng' : 'Tên người dùng hoặc email', Icons.person_outline, helper: _register ? '3–30 ký tự: a–z, số, dấu . và _' : null),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return _register ? 'Nhập tên người dùng.' : 'Nhập tên người dùng hoặc email.';
                return _register && !_userRe.hasMatch(t.toLowerCase()) ? 'Tên người dùng chưa đúng định dạng.' : null;
              },
            ),
            const SizedBox(height: Space.md),
            if (_register) ...[
              TextFormField(
                key: const Key('email'),
                controller: _email,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: deco('Email', Icons.mail_outline),
                validator: (v) => _emailRe.hasMatch((v ?? '').trim()) ? null : 'Email chưa đúng định dạng.',
              ),
              const SizedBox(height: Space.md),
            ],
            TextFormField(
              key: const Key('password'),
              controller: _password,
              obscureText: _hide,
              autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: deco(
                'Mật khẩu',
                Icons.lock_outline,
                helper: _register ? 'Từ 8 đến 64 ký tự' : null,
                suffix: IconButton(
                  tooltip: _hide ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: c.textSecondary),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
              validator: (v) {
                final p = v ?? '', n = utf8Length(p); // server đếm theo byte
                if (n == 0) return 'Nhập mật khẩu.';
                if (!_register) return null;
                if (n < 8) return 'Mật khẩu cần ít nhất 8 ký tự.';
                if (n > 64) return p.length > 64 ? 'Mật khẩu tối đa 64 ký tự.' : 'Mật khẩu quá dài: mỗi chữ có dấu tính là 2–3 ký tự.';
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: Space.md),
              Semantics(liveRegion: true, child: Text(_error!, style: context.tt.bodyMedium?.copyWith(color: StampaColors.inkRed))),
            ],
            const SizedBox(height: Space.xl),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF2F2EE)))
                  : Text(_register ? 'Tạo tài khoản' : 'Đăng nhập'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: c.brandAccent, minimumSize: const Size(44, 44)),
              onPressed: _busy ? null : _switch,
              child: Text(_register ? 'Đã có tài khoản? Đăng nhập' : 'Chưa có tài khoản? Tạo mới'),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Email + OTP (ẩn sau _altLogin)

class _EmailSheet extends ConsumerStatefulWidget {
  const _EmailSheet();

  @override
  ConsumerState<_EmailSheet> createState() => _EmailSheetState();
}

class _EmailSheetState extends ConsumerState<_EmailSheet> {
  final _email = TextEditingController();
  final _otp = TextEditingController();
  bool _codeSent = false;
  bool _sending = false;
  String? _error;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _otp.dispose();
    super.dispose();
  }

  bool get _api => ref.read(useApiProvider);

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (_api) {
        await ref.read(authProvider.notifier).requestOtp(_email.text);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (!mounted) return;
      setState(() => _codeSent = true);
    } on ApiException catch (e) {
      // STAMPA_OTP_TOO_SOON: mã trước vẫn còn hiệu lực → cho nhập mã luôn.
      if (mounted) setState(() => e.code == 'STAMPA_OTP_TOO_SOON' ? (_codeSent = true, _error = e.message) : _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verify() async {
    if (!_api) return Navigator.of(context).pop(true);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).verifyOtp(_email.text, _otp.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    final validEmail = _emailRe.hasMatch(_email.text.trim());
    final validOtp = _otp.text.length == 6;
    final inputDeco = InputDecoration(
      filled: true,
      fillColor: c.surfaceElevated,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: c.borderSubtle)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: c.borderSubtle)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.tile), borderSide: BorderSide(color: c.brandAccent, width: 1.5)),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, MediaQuery.viewInsetsOf(context).bottom + Space.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(_codeSent ? 'Nhập mã xác minh' : 'Tiếp tục bằng Email', style: context.tt.headlineMedium),
        const SizedBox(height: Space.sm),
        Text(
          _codeSent
              ? 'Mã 6 số đã được gửi tới ${_email.text.trim()} — có hiệu lực 10 phút.${_api ? '' : ' (Bản demo: nhập 6 số bất kỳ.)'}'
              : 'Chúng tôi sẽ gửi mã đăng nhập một lần — không cần mật khẩu.',
          style: context.tt.bodyMedium?.copyWith(color: c.textSecondary),
        ),
        if (_error != null) ...[
          const SizedBox(height: Space.md),
          Text(_error!, style: context.tt.bodyMedium?.copyWith(color: StampaColors.inkRed)),
        ],
        const SizedBox(height: Space.xl),
        if (!_codeSent)
          TextField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.send,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => validEmail ? _send() : null,
            decoration: inputDeco.copyWith(hintText: 'ban@vidu.com', prefixIcon: Icon(Icons.mail_outline, color: c.textSecondary)),
          )
        else
          TextField(
            controller: _otp,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            style: context.tt.displayMedium?.copyWith(letterSpacing: 12, fontFeatures: const [FontFeature.tabularFigures()]),
            decoration: inputDeco.copyWith(counterText: '', hintText: '••••••', semanticCounterText: 'Mã 6 số'),
          ),
        const SizedBox(height: Space.xl),
        FilledButton(
          onPressed: _sending ? null : (_codeSent ? (validOtp ? _verify : null) : (validEmail ? _send : null)),
          child: _sending
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF2F2EE)))
              : Text(_codeSent ? 'Xác nhận' : 'Gửi mã'),
        ),
        if (_codeSent)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.textSecondary, minimumSize: const Size(44, 44)),
            onPressed: () => setState(() {
              _codeSent = false;
              _otp.clear();
            }),
            child: const Text('Đổi email / gửi lại mã'),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Chính sách dữ liệu vị trí

class _PolicySheet extends StatelessWidget {
  const _PolicySheet();

  static const _items = [
    (Icons.phonelink_lock_outlined, 'Xử lý trên máy trước', 'Việc xác định tỉnh / quốc gia diễn ra ngay trên thiết bị. Chỉ tuyến đường bạn lưu mới được đồng bộ.'),
    (Icons.shield_outlined, 'Vùng ẩn quanh nhà', 'Tuyến đi trong bán kính bạn chọn (mặc định 1 km) bị cắt khỏi mọi chia sẻ công khai.'),
    (Icons.schedule, 'Độ trễ đăng', 'Hành trình công khai được đăng trễ (mặc định 24 giờ) để không lộ vị trí theo thời gian thực.'),
    (Icons.download_outlined, 'Quyền của bạn', 'Xem, xuất hoặc xoá toàn bộ dữ liệu bất cứ lúc nào — theo GDPR (EU), PDPA và Nghị định 13/2023/NĐ-CP về bảo vệ dữ liệu cá nhân.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.sc;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .6,
      maxChildSize: .9,
      builder: (context, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xxl),
        children: [
          Text('Chính sách dữ liệu vị trí', style: context.tt.headlineMedium),
          const SizedBox(height: Space.lg),
          for (final (icon, title, body) in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, color: c.brandAccent),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: context.tt.titleMedium),
                    const SizedBox(height: 2),
                    Text(body, style: context.tt.bodyMedium?.copyWith(color: c.textSecondary)),
                  ]),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Logo con dấu tròn

class _StampLogoPainter extends CustomPainter {
  _StampLogoPainter({required this.ink, required this.ring});
  final Color ink, ring;

  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2;
    final o = Offset(r, r);
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-.14);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink;
    canvas.drawCircle(Offset.zero, r * .95, stroke..strokeWidth = r * .07);
    canvas.drawCircle(Offset.zero, r * .62, stroke..strokeWidth = r * .03);
    // chữ chạy vòng: STAMPA · E-PASSPORT ·
    const ringText = 'STAMPA · E-PASSPORT · MEMORIES · ';
    final step = math.pi * 2 / ringText.length;
    for (var i = 0; i < ringText.length; i++) {
      final tp = TextPainter(
        text: TextSpan(text: ringText[i], style: TextStyle(color: ink, fontSize: r * .13, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      final a = -math.pi / 2 + i * step;
      canvas
        ..save()
        ..translate(math.cos(a) * r * .78, math.sin(a) * r * .78)
        ..rotate(a + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
    // tâm: chữ S + ngôi sao nhỏ
    final s1 = TextPainter(
      text: TextSpan(text: 'S', style: TextStyle(color: ink, fontSize: r * .72, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    s1.paint(canvas, Offset(-s1.width / 2, -s1.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StampLogoPainter o) => o.ink != ink || o.ring != ring;
}
