import 'package:flutter/material.dart';

/// Sentuh area kosong untuk menutup keyboard.
///
/// - Bila kolom yang fokus punya autofillHints dan masih kosong, ketukan
///   pertama hanya menutup popup autofill (keyboard tetap).
/// - Popup sistem (saran autofill / sandi kuat) kadang menurunkan keyboard
///   sendiri saat ditutup TANPA dipilih. Jika itu terjadi, keyboard
///   dimunculkan lagi.
/// - Bila saran autofill DIPILIH (teks kolom berubah lebih dari 1 karakter
///   sekaligus), keyboard dibiarkan turun seperti biasa.
class KeyboardDismisser extends StatefulWidget {
  const KeyboardDismisser({super.key, required this.child});

  final Widget child;

  @override
  State<KeyboardDismisser> createState() => _KeyboardDismisserState();
}

class _KeyboardDismisserState extends State<KeyboardDismisser>
    with WidgetsBindingObserver {
  /// Batas waktu sejak aktivitas terakhir agar turunnya keyboard dianggap
  /// ulah popup sistem, bukan keinginan pengguna.
  static const Duration _window = Duration(milliseconds: 500);

  /// Selama jangka ini setelah autofill terpilih, keyboard tidak dimunculkan lagi.
  static const Duration _autofillWindow = Duration(seconds: 2);

  /// Kolom yang ketukan pertamanya sudah dipakai untuk menutup popup autofill.
  FocusNode? _swallowedFor;

  double _lastInset = 0;
  bool _restoring = false;
  DateTime _lastActivity = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastAutofill = DateTime.fromMillisecondsSinceEpoch(0);
  TextEditingController? _watched;
  String _lastText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeListener(_onFocusChanged);
    _unwatch();
    super.dispose();
  }

  EditableTextState? _focusedEditable() {
    return FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
  }

  void _touch() => _lastActivity = DateTime.now();

  bool get _recentlyAutofilled =>
      DateTime.now().difference(_lastAutofill) < _autofillWindow;

  void _unwatch() {
    try {
      _watched?.removeListener(_onTextChanged);
    } catch (_) {
      // Controller sudah di-dispose oleh halamannya.
    }
    _watched = null;
  }

  /// Teks yang melonjak lebih dari 1 karakter sekaligus dianggap hasil autofill
  /// (atau tempel); perubahan 1 karakter dianggap ketikan biasa.
  void _onTextChanged() {
    final text = _watched?.text ?? '';
    final jump = text.length - _lastText.length;
    _lastText = text;
    if (jump > 1) {
      _lastAutofill = DateTime.now();
    } else {
      _touch();
    }
  }

  void _onFocusChanged() {
    _touch();
    final controller = _focusedEditable()?.widget.controller;
    if (identical(controller, _watched)) return;
    _unwatch();
    _watched = controller;
    _lastText = controller?.text ?? '';
    _watched?.addListener(_onTextChanged);
  }

  /// Memanggil keyboard lagi setelah jeda agar animasi turun selesai lebih dulu.
  void _restoreKeyboard([Duration delay = const Duration(milliseconds: 250)]) {
    if (_restoring) return;
    _restoring = true;

    Future<void>.delayed(delay, () {
      _restoring = false;
      if (!mounted) return;
      if (_recentlyAutofilled) return;
      _focusedEditable()?.requestKeyboard();
    });
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final inset = View.of(context).viewInsets.bottom;
    final wasOpen = _lastInset > 0;
    _lastInset = inset;

    // Hanya saat keyboard baru saja tertutup sepenuhnya.
    if (!wasOpen || inset > 0) return;
    // Kolom sudah tidak fokus (misalnya ditutup lewat ketuk atau tombol Daftar).
    if (_focusedEditable() == null) return;
    // Saran autofill dipilih: biarkan keyboard turun.
    if (_recentlyAutofilled) return;
    // Tidak ada aktivitas baru: pengguna menutupnya sendiri (misalnya tombol back).
    if (DateTime.now().difference(_lastActivity) > _window) return;

    _restoreKeyboard(const Duration(milliseconds: 250));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_focusedEditable() == null) return;
    _restoreKeyboard(const Duration(milliseconds: 400));
  }

  void _onTap() {
    _touch();
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return;

    final editable = _focusedEditable();
    final hints = editable?.widget.autofillHints;
    final hasAutofill = hints != null && hints.isNotEmpty;
    final isEmpty = editable?.widget.controller.text.isEmpty ?? false;

    if (hasAutofill && isEmpty && _swallowedFor != focus) {
      _swallowedFor = focus;
      return;
    }

    _swallowedFor = null;
    focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _onTap,
      child: widget.child,
    );
  }
}