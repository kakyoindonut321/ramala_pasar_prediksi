// ============================================================================
// RAMALA DESIGN SYSTEM  (lib/template.dart)
// ============================================================================
// Konsep : "séance / kristal peramal". Gelap pekat + oranye labu + glow tipis.
//          Spooky lewat warna & glow, BUKAN ilustrasi. Tetap terbaca sebagai app trading.
// Tema   : SATU tema gelap permanen. Jangan buat mode terang / jangan baca platformBrightness.
//
// ATURAN PAKAI (wajib untuk semua halaman & prompt berikutnya)
// 1. Jangan hardcode warna/ukuran/font. Pakai AppColors, AppText, AppSpace, AppRadius, AppMotion.
// 2. Setiap halaman dibungkus AppScaffold. Konten scroll = `children`, konten khusus = `body`.
// 3. Warna bermakna: YES=hijau, NO=merah (hanya untuk arah/hasil pasar & PnL).
//    Oranye (primary) = aksi & merek. Amber (accent) = koin/uang & sorotan. Ungu (arcane) = info/grafik sekunder.
// 4. Satu AppButton primary per layar/panel. Aksi lain: secondary/ghost. Aksi merusak: danger.
// 5. Elevasi = border + glow oranye tipis (AppColors.glow). JANGAN pakai bayangan hitam bawaan.
// 6. Semua angka (harga, saldo, jumlah) pakai AppText.number / numberSm (tabular figures).
// 7. Judul/logo = Cinzel (AppText.display/title). Teks lain = Inter.
// 8. Loading = AppSkeleton (daftar/kartu) atau AppLoading (aksi). Kosong = EmptyState. Gagal = ErrorState (+retry).
// 9. Umpan balik singkat = AppToast. Konfirmasi aksi berisiko = AppConfirmDialog. Panel aksi = AppBottomSheet.
// 10. Input pengguna = AppTextField / AppSearchBar; validator diambil dari core/validators (jangan inline di halaman).
// 11. Status market selalu lewat MarketStatus.from(status, closeAt) ("closed" dihitung di client).
// 12. Teks UI berbahasa Indonesia, singkat. Radius & spasi hanya dari skala di bawah.
// 13. WARNA LOKAL (opsional): tiap komponen punya parameter warna opsional (backgroundColor,
//     borderColor, textColor, iconColor, dst.). Isi di halaman untuk mengubah SATU komponen saja;
//     kosong (null) = tampilan bawaan template, tidak berubah. Nilai override tetap sebaiknya
//     dari AppColors.*, mis. AppButton(backgroundColor: AppColors.accent).
//
// IMPORT: import 'package:ramala/template.dart';
// PAKET: google_fonts, cached_network_image, fl_chart, intl.  ASET: assets/gambar/logo_ramala.png
// ============================================================================

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ============================================================================
// 1. TOKEN
// ============================================================================

/// Warna. Semua warna UI HARUS dari sini.
class AppColors {
  static const bg = Color(0xFF0B0710); // latar halaman (void)
  static const surface = Color(0xFF150E1C); // input, nav bar, sheet
  static const card = Color(0xFF1E1428); // kartu
  static const border = Color(0xFF2E2140); // garis tepi
  static const primary = Color(0xFFFF7A1A); // oranye labu: aksi & merek
  static const onPrimary = Color(0xFF1A0A00); // teks di atas primary
  static const accent = Color(0xFFFFC24A); // amber: koin, sorotan, peringatan
  static const arcane = Color(0xFF8B5CF6); // ungu: info, grafik sekunder
  static const yes = Color(0xFF7EE08A); // YES / untung
  static const no = Color(0xFFF0455A); // NO / rugi / error
  static const text = Color(0xFFF4EDE4); // teks utama
  static const textDim = Color(0xFFA89BB8); // teks sekunder
  static const textMuted = Color(0xFF6E617E); // placeholder, disabled

  /// Glow tipis pengganti elevasi.
  static List<BoxShadow> glow([Color c = primary]) => [
    BoxShadow(color: c.withValues(alpha: .28), blurRadius: 18),
  ];
}

/// Tipografi. Cinzel = judul/logo, Inter = isi. Angka selalu tabular.
class AppText {
  static const _tab = [FontFeature.tabularFigures()];
  static TextStyle _inter(
    double s,
    FontWeight w,
    Color c, {
    bool tab = false,
  }) => GoogleFonts.inter(
    fontSize: s,
    fontWeight: w,
    color: c,
    height: 1.35,
    fontFeatures: tab ? _tab : null,
  );
  static TextStyle _cinzel(double s, FontWeight w) => GoogleFonts.cinzel(
    fontSize: s,
    fontWeight: w,
    color: AppColors.text,
    letterSpacing: 1.2,
  );

  static TextStyle get display => _cinzel(28, FontWeight.w700); // logo, hero
  static TextStyle get title =>
      _cinzel(20, FontWeight.w700); // judul halaman/dialog
  static TextStyle get heading =>
      _inter(16, FontWeight.w600, AppColors.text); // judul kartu/seksi
  static TextStyle get body => _inter(14, FontWeight.w400, AppColors.text);
  static TextStyle get bodyDim =>
      _inter(14, FontWeight.w400, AppColors.textDim);
  static TextStyle get label =>
      _inter(13, FontWeight.w600, AppColors.text); // tombol, chip
  static TextStyle get caption =>
      _inter(12, FontWeight.w400, AppColors.textDim);
  static TextStyle get number =>
      _inter(22, FontWeight.w700, AppColors.text, tab: true);
  static TextStyle get numberSm =>
      _inter(14, FontWeight.w600, AppColors.text, tab: true);
}

/// Skala spasi.
class AppSpace {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
}

/// Skala radius sudut.
class AppRadius {
  static const sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, pill = 999.0;
}

/// Gerak: singkat dan halus.
class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const curve = Curves.easeOutCubic;
}

/// Pemformat tampilan (data mentah tetap angka di model).
class Fmt {
  static final _n = NumberFormat('#,##0.##');
  static String coin(num v) => _n.format(v);
  static String pct(double p) => '${(p * 100).round()}%';
}

/// Jarak vertikal ringkas: `const Gap(AppSpace.lg)`.
class Gap extends SizedBox {
  const Gap(double h, {super.key}) : super(height: h);
}

// ============================================================================
// 2. TEMA
// ============================================================================

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.accent,
        tertiary: AppColors.arcane,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        error: AppColors.no,
        outline: AppColors.border,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme)
          .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: .3),
        selectionHandleColor: AppColors.primary,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        height: 66,
        indicatorColor: AppColors.primary.withValues(alpha: .18),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => AppText.caption.copyWith(
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textDim,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textDim,
          ),
        ),
      ),
    );
  }
}

/// Dekorasi input seragam (dipakai AppTextField, AppSearchBar & AppDropdown).
/// Semua parameter warna opsional; null = warna bawaan template.
class AppInput {
  static InputDecoration decoration({
    String? label,
    String? hint,
    IconData? icon,
    Widget? suffix,
    Color? fillColor, // latar field (bawaan: surface)
    Color? borderColor, // garis tepi biasa (bawaan: border)
    Color? focusedBorderColor, // garis tepi saat fokus (bawaan: primary)
    Color? errorColor, // garis tepi & teks error (bawaan: no)
    Color? labelColor, // teks label (bawaan: textDim)
    Color? hintColor, // teks petunjuk (bawaan: textMuted)
    Color? iconColor, // ikon depan & belakang (bawaan: textDim)
  }) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c, width: w),
    );
    final line = borderColor ?? AppColors.border;
    final error = errorColor ?? AppColors.no;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      suffixIcon: suffix,
      prefixIconColor: iconColor ?? AppColors.textDim,
      suffixIconColor: iconColor ?? AppColors.textDim,
      filled: true,
      fillColor: fillColor ?? AppColors.surface,
      labelStyle: AppText.bodyDim.copyWith(color: labelColor),
      hintStyle: AppText.bodyDim.copyWith(
        color: hintColor ?? AppColors.textMuted,
      ),
      errorStyle: AppText.caption.copyWith(color: error),
      counterStyle: AppText.caption,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: 14,
      ),
      border: b(line),
      enabledBorder: b(line),
      focusedBorder: b(focusedBorderColor ?? AppColors.primary, 1.5),
      errorBorder: b(error),
      focusedErrorBorder: b(error, 1.5),
    );
  }
}

/// Salinan AppInput; parameter warna opsionalnya sama persis.
class AppInputA {
  static InputDecoration decoration({
    String? label,
    String? hint,
    IconData? icon,
    Widget? suffix,
    Color? fillColor, // latar field (bawaan: surface)
    Color? borderColor, // garis tepi biasa (bawaan: border)
    Color? focusedBorderColor, // garis tepi saat fokus (bawaan: primary)
    Color? errorColor, // garis tepi & teks error (bawaan: no)
    Color? labelColor, // teks label (bawaan: textDim)
    Color? hintColor, // teks petunjuk (bawaan: textMuted)
    Color? iconColor, // ikon depan & belakang (bawaan: textDim)
  }) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c, width: w),
    );
    final line = borderColor ?? AppColors.border;
    final error = errorColor ?? AppColors.no;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      suffixIcon: suffix,
      prefixIconColor: iconColor ?? AppColors.textDim,
      suffixIconColor: iconColor ?? AppColors.textDim,
      filled: true,
      fillColor: fillColor ?? AppColors.surface,
      labelStyle: AppText.bodyDim.copyWith(color: labelColor),
      hintStyle: AppText.bodyDim.copyWith(
        color: hintColor ?? AppColors.textMuted,
      ),
      errorStyle: AppText.caption.copyWith(color: error),
      counterStyle: AppText.caption,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: 14,
      ),
      border: b(line),
      enabledBorder: b(line),
      focusedBorder: b(focusedBorderColor ?? AppColors.primary, 1.5),
      errorBorder: b(error),
      focusedErrorBorder: b(error, 1.5),
    );
  }
}

// ============================================================================
// 3. HALAMAN & NAVIGASI
// ============================================================================

/// Kerangka SEMUA halaman. `children` = daftar scroll (padding otomatis),
/// `body` = konten bebas. `onRefresh` mengaktifkan pull-to-refresh.
/// Warna opsional (null = bawaan):
/// - backgroundColor: warna dasar halaman. Diisi TANPA spotlightColor = latar polos
///   (tanpa sorotan ungu di atas). Diisi bersama spotlightColor = tetap gradasi.
/// - spotlightColor: warna sorotan di bagian atas halaman.
/// - appBarColor, titleColor, appBarIconColor: latar, judul & ikon AppBar.
/// - refreshColor, refreshBackgroundColor: indikator pull-to-refresh.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.actions,
    this.children,
    this.body,
    this.onRefresh,
    this.bottomNav,
    this.fab,
    this.fabLocation,
    this.backgroundColor,
    this.spotlightColor,
    this.appBarColor,
    this.titleColor,
    this.appBarIconColor,
    this.refreshColor,
    this.refreshBackgroundColor,
  }) : assert(children != null || body != null);

  final String? title;
  final List<Widget>? actions;
  final List<Widget>? children;
  final Widget? body;
  final Future<void> Function()? onRefresh;
  final Widget? bottomNav;
  final Widget? fab;
  final FloatingActionButtonLocation?
  fabLocation; // null = default (kanan bawah)
  final Color? backgroundColor, spotlightColor;
  final Color? appBarColor, titleColor, appBarIconColor;
  final Color? refreshColor, refreshBackgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget content =
        body ??
        ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpace.lg),
          children: children!,
        );
    if (onRefresh != null && body == null) {
      content = RefreshIndicator(
        color: refreshColor ?? AppColors.primary,
        backgroundColor: refreshBackgroundColor ?? AppColors.card,
        onRefresh: onRefresh!,
        child: content,
      );
    }
    final flat = backgroundColor != null && spotlightColor == null;
    return Container(
      decoration: BoxDecoration(
        color: flat ? backgroundColor : null,
        gradient: flat
            ? null
            : RadialGradient(
                center: const Alignment(0, -1.1),
                radius: 1.3,
                colors: [
                  spotlightColor ?? const Color(0xFF2A1238),
                  backgroundColor ?? AppColors.bg,
                ],
                stops: const [0, .75],
              ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: title == null
            ? null
            : AppBar(
                backgroundColor: appBarColor ?? Colors.transparent,
                foregroundColor: appBarIconColor,
                elevation: 0,
                scrolledUnderElevation: 0,
                centerTitle: true,
                title: Text(
                  title!,
                  style: AppText.title.copyWith(color: titleColor),
                ),
                actions: actions,
              ),
        floatingActionButton: fab,
        floatingActionButtonLocation: fabLocation,
        bottomNavigationBar: bottomNav,
        body: SafeArea(
          top: title == null,
          bottom: bottomNav == null,
          child: content,
        ),
      ),
    );
  }
}

class AppNavItem {
  const AppNavItem(this.icon, this.label, [this.activeIcon]);
  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

/// Bottom navigation (gaya dari NavigationBarTheme). Maks 5 item.
/// Warna opsional (null = bawaan): backgroundColor (surface), borderColor (garis atas),
/// selectedColor (ikon & label aktif, primary), unselectedColor (textDim),
/// indicatorColor (sorot item aktif; bila kosong mengikuti selectedColor).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.current,
    required this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
  });
  final List<AppNavItem> items;
  final int current;
  final ValueChanged<int> onTap;
  final Color? backgroundColor, borderColor;
  final Color? selectedColor, unselectedColor, indicatorColor;

  @override
  Widget build(BuildContext context) {
    Widget bar = NavigationBar(
      selectedIndex: current,
      onDestinationSelected: onTap,
      backgroundColor: backgroundColor,
      indicatorColor: indicatorColor ?? selectedColor?.withValues(alpha: .18),
      destinations: [
        for (final i in items)
          NavigationDestination(
            icon: Icon(i.icon),
            selectedIcon: Icon(i.activeIcon ?? i.icon),
            label: i.label,
          ),
      ],
    );
    if (selectedColor != null || unselectedColor != null) {
      final on = selectedColor ?? AppColors.primary;
      final off = unselectedColor ?? AppColors.textDim;
      bar = NavigationBarTheme(
        data: Theme.of(context).navigationBarTheme.copyWith(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (s) => AppText.caption.copyWith(
              color: s.contains(WidgetState.selected) ? on : off,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? on : off,
            ),
          ),
        ),
        child: bar,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor ?? AppColors.border)),
      ),
      child: bar,
    );
  }
}

/// Logo dari assets/gambar/logo_ramala.png (fallback ikon jika aset belum ada).
/// Warna opsional: nameColor (teks RAMALA, primary), iconColor (ikon fallback, primary).
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 96,
    this.showName = true,
    this.nameColor,
    this.iconColor,
  });
  final double size;
  final bool showName;
  final Color? nameColor, iconColor;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/gambar/logo_ramala.png',
        height: size,
        errorBuilder: (_, __, ___) => Icon(
          Icons.auto_awesome,
          size: size * .6,
          color: iconColor ?? AppColors.primary,
        ),
      ),
      if (showName) ...[
        const Gap(AppSpace.sm),
        Text(
          'RAMALA',
          style: AppText.display.copyWith(
            color: nameColor ?? AppColors.primary,
          ),
        ),
      ],
    ],
  );
}

// ============================================================================
// 4. INPUT
// ============================================================================

enum AppButtonVariant { primary, secondary, ghost, danger }

/// Tombol. primary = aksi utama (ada glow). `loading` mengunci tombol.
/// Warna opsional (null = ikut variant): backgroundColor, foregroundColor (teks & ikon),
/// borderColor, glowColor. Pada primary, border & glow ikut backgroundColor bila diisi.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.glowColor,
  });
  final String label;
  final VoidCallback? onPressed; // null = disabled
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading, expanded;
  final Color? backgroundColor, foregroundColor, borderColor, glowColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final isPrimary = variant == AppButtonVariant.primary;
    final (baseBg, baseFg, baseBorder) = switch (variant) {
      AppButtonVariant.primary => (
        AppColors.primary,
        AppColors.onPrimary,
        AppColors.primary,
      ),
      AppButtonVariant.secondary => (
        AppColors.card,
        AppColors.text,
        AppColors.border,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        AppColors.primary,
        Colors.transparent,
      ),
      AppButtonVariant.danger => (
        AppColors.no.withValues(alpha: .15),
        AppColors.no,
        AppColors.no,
      ),
    };
    final bg = backgroundColor ?? baseBg;
    final fg = foregroundColor ?? baseFg;
    final border =
        borderColor ?? (isPrimary ? backgroundColor : null) ?? baseBorder;
    final r = BorderRadius.circular(AppRadius.md);
    final content = loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: AppSpace.sm),
              ],
              Text(label, style: AppText.label.copyWith(color: fg)),
            ],
          );
    return Opacity(
      opacity: enabled || loading ? 1 : .45,
      child: SizedBox(
        width: expanded ? double.infinity : null,
        height: 48,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: r,
            boxShadow: isPrimary && enabled
                ? AppColors.glow(
                    glowColor ?? backgroundColor ?? AppColors.primary,
                  )
                : null,
          ),
          child: Material(
            color: bg,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: r,
              side: BorderSide(color: border),
            ),
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: Center(
                widthFactor: expanded ? null : 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Field teks. `password: true` menambah tombol lihat/sembunyi.
/// validator: ambil dari core/validators. formatters: batasi karakter yang boleh diketik.
/// Warna opsional (null = bawaan): fillColor (surface), textColor (text), labelColor (textDim),
/// hintColor (textMuted), iconColor (textDim), borderColor (border),
/// focusedBorderColor (primary), errorColor (no), cursorColor (primary).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.validator,
    this.password = false,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.formatters,
    this.onChanged,
    this.action,
    this.enabled = true,
    this.fillColor,
    this.textColor,
    this.labelColor,
    this.hintColor,
    this.iconColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.cursorColor,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final String? Function(String?)? validator;
  final bool password, enabled;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final TextInputAction? action;
  final Color? fillColor, textColor, labelColor, hintColor, iconColor;
  final Color? borderColor, focusedBorderColor, errorColor, cursorColor;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    enabled: widget.enabled,
    obscureText: widget.password && _hide,
    keyboardType: widget.keyboardType,
    maxLength: widget.maxLength,
    maxLines: widget.password ? 1 : widget.maxLines,
    inputFormatters: widget.formatters,
    onChanged: widget.onChanged,
    textInputAction: widget.action,
    validator: widget.validator,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    cursorColor: widget.cursorColor,
    style: AppText.body.copyWith(color: widget.textColor),
    decoration: AppInput.decoration(
      label: widget.label,
      hint: widget.hint,
      icon: widget.icon,
      fillColor: widget.fillColor,
      borderColor: widget.borderColor,
      focusedBorderColor: widget.focusedBorderColor,
      errorColor: widget.errorColor,
      labelColor: widget.labelColor,
      hintColor: widget.hintColor,
      iconColor: widget.iconColor,
      suffix: widget.password
          ? IconButton(
              icon: Icon(
                _hide
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _hide = !_hide),
            )
          : null,
    ),
  );
}

/// Pencarian dengan debounce 400 ms (hemat query). `onSearch` menerima teks yang sudah dirapikan.
/// Warna opsional (null = bawaan): fillColor (surface), textColor (text), hintColor (textMuted),
/// iconColor (textDim), borderColor (border), focusedBorderColor (primary), cursorColor (primary).
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.onSearch,
    this.hint = 'Cari market...',
    this.fillColor,
    this.textColor,
    this.hintColor,
    this.iconColor,
    this.borderColor,
    this.focusedBorderColor,
    this.cursorColor,
  });
  final ValueChanged<String> onSearch;
  final String hint;
  final Color? fillColor, textColor, hintColor, iconColor;
  final Color? borderColor, focusedBorderColor, cursorColor;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  final _c = TextEditingController();
  Timer? _t;

  void _changed(String v) {
    setState(() {});
    _t?.cancel();
    _t = Timer(
      const Duration(milliseconds: 400),
      () => widget.onSearch(v.trim()),
    );
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    onChanged: _changed,
    maxLength: 60,
    cursorColor: widget.cursorColor,
    style: AppText.body.copyWith(color: widget.textColor),
    textInputAction: TextInputAction.search,
    decoration: AppInput.decoration(
      hint: widget.hint,
      icon: Icons.search_rounded,
      fillColor: widget.fillColor,
      borderColor: widget.borderColor,
      focusedBorderColor: widget.focusedBorderColor,
      hintColor: widget.hintColor,
      iconColor: widget.iconColor,
      suffix: _c.text.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _c.clear();
                _changed('');
              },
            ),
    ).copyWith(counterText: ''),
  );
}

/// Chip filter (kategori, urutan).
/// Warna opsional (null = bawaan): selectedColor (teks, garis & sorot saat dipilih, primary),
/// selectedBackgroundColor (latar saat dipilih; bila kosong = selectedColor transparan),
/// backgroundColor / borderColor / textColor (saat TIDAK dipilih: surface / border / textDim).
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor,
    this.selectedBackgroundColor,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedColor, selectedBackgroundColor;
  final Color? backgroundColor, borderColor, textColor;

  @override
  Widget build(BuildContext context) {
    final on = selectedColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? (selectedBackgroundColor ?? on.withValues(alpha: .18))
              : (backgroundColor ?? AppColors.surface),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? on : (borderColor ?? AppColors.border),
          ),
        ),
        child: Text(
          label,
          style: AppText.label.copyWith(
            color: selected ? on : (textColor ?? AppColors.textDim),
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon persegi seukuran field input; `badge` = titik penanda pengaturan aktif.
/// Warna opsional (null = bawaan): backgroundColor (surface), iconColor & borderColor
/// (keadaan biasa: textDim / border), activeColor (ikon, garis & titik saat badge aktif, primary).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badge = false,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.activeColor,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool badge;
  final Color? backgroundColor, iconColor, borderColor, activeColor;

  @override
  Widget build(BuildContext context) {
    final active = activeColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: backgroundColor ?? AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: badge ? active : (borderColor ?? AppColors.border),
              ),
            ),
            child: Icon(
              icon,
              color: badge ? active : (iconColor ?? AppColors.textDim),
            ),
          ),
          if (badge)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Chip dua baris, scroll horizontal. Urutan: kiri-atas, kiri-bawah, kanan-atas, ...
/// (genap di baris atas, ganjil di baris bawah, tiap baris selebar isinya).
class AppChipRows extends StatelessWidget {
  const AppChipRows({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final top = <Widget>[], bottom = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      (i.isEven ? top : bottom).add(children[i]);
    }
    Widget row(List<Widget> r) => Row(
      children: [
        for (var i = 0; i < r.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.sm),
          r[i],
        ],
      ],
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(top),
          if (bottom.isNotEmpty) ...[const Gap(AppSpace.sm), row(bottom)],
        ],
      ),
    );
  }
}

class AppSegmentOption<T> {
  const AppSegmentOption(
    this.value,
    this.label, {
    this.color = AppColors.primary,
  });
  final T value;
  final String label;
  final Color color; // YES = AppColors.yes, NO = AppColors.no
}

/// Pilihan eksklusif 2-3 opsi (YES/NO, Beli/Jual).
/// Warna segmen terpilih = `color` pada AppSegmentOption. Warna opsional untuk segmen
/// TIDAK terpilih (null = bawaan): backgroundColor (surface), borderColor (border), textColor (textDim).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
  });
  final List<AppSegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final Color? backgroundColor, borderColor, textColor;

  @override
  Widget build(BuildContext context) {
    final idleBg = backgroundColor ?? AppColors.surface;
    final idleLine = borderColor ?? AppColors.border;
    final idleText = textColor ?? AppColors.textDim;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.sm),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(options[i].value),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: options[i].value == value
                      ? options[i].color.withValues(alpha: .18)
                      : idleBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: options[i].value == value
                        ? options[i].color
                        : idleLine,
                    width: options[i].value == value ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  options[i].label,
                  style: AppText.label.copyWith(
                    color: options[i].value == value
                        ? options[i].color
                        : idleText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Stepper jumlah (mis. share). Nilai selalu di-clamp ke min..max.
/// Warna opsional (null = bawaan): backgroundColor (surface), borderColor (border),
/// buttonColor (latar tombol +/-, card), iconColor (ikon +/-, text),
/// valueColor (angka, text), labelColor (teks kecil, textDim).
class AppAmountStepper extends StatelessWidget {
  const AppAmountStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 1000,
    this.step = 1,
    this.label = 'Jumlah share',
    this.backgroundColor,
    this.borderColor,
    this.buttonColor,
    this.iconColor,
    this.valueColor,
    this.labelColor,
  });
  final double value, min, max, step;
  final ValueChanged<double> onChanged;
  final String label;
  final Color? backgroundColor, borderColor, buttonColor;
  final Color? iconColor, valueColor, labelColor;

  Widget _btn(IconData i, bool on, VoidCallback f) => IconButton(
    onPressed: on ? f : null,
    icon: Icon(i),
    style: IconButton.styleFrom(
      backgroundColor: buttonColor ?? AppColors.card,
      foregroundColor: iconColor ?? AppColors.text,
      side: BorderSide(color: borderColor ?? AppColors.border),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.sm),
    decoration: BoxDecoration(
      color: backgroundColor ?? AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: borderColor ?? AppColors.border),
    ),
    child: Row(
      children: [
        _btn(
          Icons.remove,
          value > min,
          () => onChanged((value - step).clamp(min, max).toDouble()),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                value % 1 == 0
                    ? value.toStringAsFixed(0)
                    : value.toStringAsFixed(2),
                style: AppText.number.copyWith(color: valueColor),
              ),
              Text(label, style: AppText.caption.copyWith(color: labelColor)),
            ],
          ),
        ),
        _btn(
          Icons.add,
          value < max,
          () => onChanged((value + step).clamp(min, max).toDouble()),
        ),
      ],
    ),
  );
}

// ============================================================================
// 5. TAMPILAN DATA
// ============================================================================

/// Kartu dasar. `glow` untuk penekanan (maks 1 per layar). `onTap` null = tidak interaktif.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (border; saat glow = primary),
/// glowColor (warna garis & cahaya saat `glow: true`, primary).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.glow = false,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.borderColor,
    this.backgroundColor,
    this.glowColor,
  });
  final Widget child;
  final VoidCallback? onTap;
  final bool glow;
  final EdgeInsets padding;
  final Color? borderColor, backgroundColor, glowColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.lg);
    final glowTone = glowColor ?? AppColors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.card,
        borderRadius: r,
        border: Border.all(
          color: borderColor ?? (glow ? glowTone : AppColors.border),
        ),
        boxShadow: glow ? AppColors.glow(glowTone) : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Label kecil berwarna (kategori, status).
/// `color` = warna dasar (teks + latar transparan). Opsional: textColor (bila ingin
/// teks beda dari `color`), backgroundColor (bila ingin latar beda dari `color`).
class AppBadge extends StatelessWidget {
  const AppBadge(
    this.text, {
    super.key,
    this.color = AppColors.arcane,
    this.textColor,
    this.backgroundColor,
  });
  final String text;
  final Color color;
  final Color? textColor, backgroundColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 3),
    decoration: BoxDecoration(
      color: backgroundColor ?? color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      text,
      style: AppText.caption.copyWith(
        color: textColor ?? color,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Status market. Status "closed" TIDAK ada di database; dihitung dari close_at.
enum MarketStatus {
  open('Terbuka', AppColors.yes),
  closed('Ditutup', AppColors.accent),
  resolved('Selesai', AppColors.arcane),
  cancelled('Batal', AppColors.textDim);

  const MarketStatus(this.label, this.color);
  final String label;
  final Color color;

  static MarketStatus from(String status, DateTime closeAt) {
    if (status == 'resolved') return resolved;
    if (status == 'cancelled') return cancelled;
    return closeAt.isBefore(DateTime.now()) ? closed : open;
  }
}

/// Angka koin dengan ikon amber.
/// Warna opsional: iconColor (ikon koin, accent), textColor (angka; bawaan dari style).
class CoinText extends StatelessWidget {
  const CoinText(
    this.value, {
    super.key,
    this.style,
    this.iconColor,
    this.textColor,
  });
  final num value;
  final TextStyle? style;
  final Color? iconColor, textColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.toll_rounded, size: 16, color: iconColor ?? AppColors.accent),
      const SizedBox(width: AppSpace.xs),
      Text(
        Fmt.coin(value),
        style: (style ?? AppText.numberSm).copyWith(color: textColor),
      ),
    ],
  );
}

/// Bar peluang YES vs NO. `yes` = 0..1 (price_yes dari database).
/// Warna opsional: yesColor (teks & bar YES, yes), noColor (teks & latar bar NO, no).
class ProbabilityBar extends StatelessWidget {
  const ProbabilityBar({
    super.key,
    required this.yes,
    this.yesColor,
    this.noColor,
  });
  final double yes;
  final Color? yesColor, noColor;

  @override
  Widget build(BuildContext context) {
    final p = yes.clamp(0.0, 1.0).toDouble();
    final yesTone = yesColor ?? AppColors.yes;
    final noTone = noColor ?? AppColors.no;
    return Column(
      children: [
        Row(
          children: [
            Text(
              'YES ${Fmt.pct(p)}',
              style: AppText.numberSm.copyWith(color: yesTone),
            ),
            const Spacer(),
            Text(
              'NO ${Fmt.pct(1 - p)}',
              style: AppText.numberSm.copyWith(color: noTone),
            ),
          ],
        ),
        const Gap(6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: noTone.withValues(alpha: .35)),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: p),
                  duration: AppMotion.normal,
                  curve: AppMotion.curve,
                  builder: (_, v, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: v,
                    child: Container(color: yesTone),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu market untuk daftar. Data diambil dari baris tabel `markets`.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (border),
/// titleColor (text), categoryColor (badge kategori, arcane), statusColor (badge status,
/// ikut MarketStatus), volumeColor (angka volume, textDim), coinColor (ikon koin, accent),
/// footerColor (teks bawah, textDim), yesColor / noColor (bar peluang, yes / no).
class MarketCard extends StatelessWidget {
  const MarketCard({
    super.key,
    required this.title,
    required this.category,
    required this.priceYes,
    required this.volume,
    required this.status,
    required this.footer,
    this.imageUrl,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.titleColor,
    this.categoryColor,
    this.statusColor,
    this.volumeColor,
    this.coinColor,
    this.footerColor,
    this.yesColor,
    this.noColor,
  });
  final String title, category, footer;
  final double priceYes, volume;
  final MarketStatus status;
  final String? imageUrl;
  final VoidCallback? onTap;
  final Color? backgroundColor, borderColor, titleColor;
  final Color? categoryColor, statusColor, volumeColor, coinColor;
  final Color? footerColor, yesColor, noColor;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    backgroundColor: backgroundColor,
    borderColor: borderColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppBadge(
              category.toUpperCase(),
              color: categoryColor ?? AppColors.arcane,
            ),
            const SizedBox(width: AppSpace.sm),
            AppBadge(status.label, color: statusColor ?? status.color),
            const Spacer(),
            CoinText(
              volume,
              style: AppText.caption,
              iconColor: coinColor,
              textColor: volumeColor,
            ),
          ],
        ),
        const Gap(AppSpace.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: CachedNetworkImage(
                  imageUrl: imageUrl!,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) =>
                      const SizedBox(width: 52, height: 52),
                ),
              ),
              const SizedBox(width: AppSpace.md),
            ],
            Expanded(
              child: Text(
                title,
                style: AppText.heading.copyWith(color: titleColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const Gap(AppSpace.lg),
        ProbabilityBar(yes: priceYes, yesColor: yesColor, noColor: noColor),
        const Gap(AppSpace.md),
        Text(footer, style: AppText.caption.copyWith(color: footerColor)),
      ],
    ),
  );
}

/// Angka ringkas (saldo, PnL). `delta` != null menampilkan panah hijau/merah.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (border),
/// labelColor (textDim), valueColor (text), iconColor (accent),
/// positiveColor / negativeColor (delta naik / turun, yes / no).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.delta,
    this.backgroundColor,
    this.borderColor,
    this.labelColor,
    this.valueColor,
    this.iconColor,
    this.positiveColor,
    this.negativeColor,
  });
  final String label, value;
  final IconData? icon;
  final double? delta;
  final Color? backgroundColor, borderColor, labelColor, valueColor;
  final Color? iconColor, positiveColor, negativeColor;

  @override
  Widget build(BuildContext context) => AppCard(
    backgroundColor: backgroundColor,
    borderColor: borderColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? AppColors.accent),
              const SizedBox(width: AppSpace.xs),
            ],
            Text(label, style: AppText.caption.copyWith(color: labelColor)),
          ],
        ),
        const Gap(AppSpace.sm),
        Text(value, style: AppText.number.copyWith(color: valueColor)),
        if (delta != null) ...[
          const Gap(AppSpace.xs),
          Text(
            '${delta! >= 0 ? '▲' : '▼'} ${Fmt.coin(delta!.abs())}',
            style: AppText.numberSm.copyWith(
              color: delta! >= 0
                  ? (positiveColor ?? AppColors.yes)
                  : (negativeColor ?? AppColors.no),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Foto profil bulat; jika tidak ada URL tampil huruf awal.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (primary),
/// glowColor (cahaya; bila kosong ikut borderColor), initialColor (huruf awal, primary).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.url,
    this.radius = 24,
    this.backgroundColor,
    this.borderColor,
    this.glowColor,
    this.initialColor,
  });
  final String name;
  final String? url;
  final double radius;
  final Color? backgroundColor, borderColor, glowColor, initialColor;

  @override
  Widget build(BuildContext context) {
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: AppText.title.copyWith(
          fontSize: radius * .8,
          color: initialColor ?? AppColors.primary,
        ),
      ),
    );
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? AppColors.card,
        border: Border.all(color: borderColor ?? AppColors.primary, width: 2),
        boxShadow: AppColors.glow(
          glowColor ?? borderColor ?? AppColors.primary,
        ),
      ),
      child: ClipOval(
        child: url == null
            ? initial
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => initial,
              ),
      ),
    );
  }
}

/// Judul seksi + aksi opsional ("Lihat semua").
/// Warna opsional: titleColor (text), actionColor (primary).
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.titleColor,
    this.actionColor,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final Color? titleColor, actionColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.md),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppText.heading.copyWith(color: titleColor),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: AppText.label.copyWith(
                color: actionColor ?? AppColors.primary,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Baris menu (profil, pengaturan). Letakkan di dalam AppCard(padding: EdgeInsets.zero).
/// Warna opsional (null = bawaan; `danger` otomatis merah): backgroundColor (transparan),
/// iconColor (primary), titleColor (text), subtitleColor (textDim), chevronColor (textMuted).
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.danger = false,
    this.trailing,
    this.backgroundColor,
    this.iconColor,
    this.titleColor,
    this.subtitleColor,
    this.chevronColor,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;
  final Widget? trailing; // menggantikan chevron bila diisi
  final Color? backgroundColor, iconColor, titleColor;
  final Color? subtitleColor, chevronColor;

  @override
  Widget build(BuildContext context) {
    final c = titleColor ?? (danger ? AppColors.no : AppColors.text);
    final tile = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? (danger ? AppColors.no : AppColors.primary),
              size: 22,
            ),
            const SizedBox(width: AppSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body.copyWith(color: c)),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(color: subtitleColor),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (!danger)
              Icon(
                Icons.chevron_right_rounded,
                color: chevronColor ?? AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
    return backgroundColor == null
        ? tile
        : Material(color: backgroundColor, child: tile);
  }
}

/// Grafik harga YES (0..1). Semua grafik garis di app memakai gaya ini.
/// Warna opsional (null = bawaan): lineColor (garis, primary), areaColor (isian di bawah garis;
/// bila kosong ikut lineColor), gridColor (garis kisi, border), labelColor (angka sumbu, textDim).
class PriceChart extends StatelessWidget {
  const PriceChart({
    super.key,
    required this.data,
    this.height = 160,
    this.lineColor,
    this.areaColor,
    this.gridColor,
    this.labelColor,
  });
  final List<double> data;
  final double height;
  final Color? lineColor, areaColor, gridColor, labelColor;

  @override
  Widget build(BuildContext context) {
    const hide = AxisTitles(sideTitles: SideTitles(showTitles: false));
    final line = lineColor ?? AppColors.primary;
    final area = areaColor ?? line;
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 1,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: .25,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: gridColor ?? AppColors.border, strokeWidth: .6),
          ),
          titlesData: FlTitlesData(
            topTitles: hide,
            rightTitles: hide,
            bottomTitles: hide,
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                interval: .25,
                getTitlesWidget: (v, _) => Text(
                  Fmt.pct(v),
                  style: AppText.caption.copyWith(color: labelColor),
                ),
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), data[i]),
              ],
              isCurved: true,
              color: line,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    area.withValues(alpha: .3),
                    area.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 6. UMPAN BALIK & STATE
// ============================================================================

/// Spinner untuk aksi/halaman singkat. Warna opsional: color (bawaan: primary dari tema).
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: CircularProgressIndicator(color: color),
    ),
  );
}

/// Placeholder berdenyut untuk daftar/kartu yang sedang dimuat.
/// Warna opsional (berdenyut dari baseColor ke highlightColor): baseColor (card), highlightColor (border).
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
    this.baseColor,
    this.highlightColor,
  });
  final double? width;
  final double height, radius;
  final Color? baseColor, highlightColor;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Color.lerp(
          widget.baseColor ?? AppColors.card,
          widget.highlightColor ?? AppColors.border,
          _c.value,
        ),
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    ),
  );
}

class _StateView extends StatelessWidget {
  const _StateView(
    this.icon,
    this.color,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction, {
    this.titleColor,
    this.messageColor,
  });
  final IconData icon;
  final Color color;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? titleColor, messageColor;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: .12),
              border: Border.all(color: color.withValues(alpha: .5)),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const Gap(AppSpace.lg),
          Text(
            title,
            style: AppText.heading.copyWith(color: titleColor),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpace.xs),
          Text(
            message,
            style: AppText.bodyDim.copyWith(color: messageColor),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null) ...[
            const Gap(AppSpace.lg),
            AppButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: AppButtonVariant.secondary,
              expanded: false,
            ),
          ],
        ],
      ),
    ),
  );
}

/// Data kosong (daftar belum ada isi) — versi gambar bulat dari asset.
/// Clone dari [EmptyState]; ukuran, border, dan layout identik,
/// hanya isi lingkaran diganti Image.asset alih-alih Icon.
/// Warna opsional (null = bawaan): color (latar lingkaran & ikon fallback, arcane),
/// borderColor (garis lingkaran, primary), titleColor (text), messageColor (textDim).
class EmptyStateImage extends StatelessWidget {
  const EmptyStateImage({
    super.key,
    required this.title,
    required this.message,
    required this.image,
    this.actionLabel,
    this.onAction,
    this.color,
    this.borderColor,
    this.titleColor,
    this.messageColor,
  });
  final String title, message, image;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? color, borderColor, titleColor, messageColor;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? AppColors.arcane;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tone.withValues(alpha: .12),
                border: Border.all(color: borderColor ?? AppColors.primary),
              ),
              child: ClipOval(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.image_not_supported_outlined,
                    color: tone,
                    size: 32,
                  ),
                ),
              ),
            ),
            const Gap(AppSpace.lg),
            Text(
              title,
              style: AppText.heading.copyWith(color: titleColor),
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpace.xs),
            Text(
              message,
              style: AppText.bodyDim.copyWith(color: messageColor),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const Gap(AppSpace.lg),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: AppButtonVariant.secondary,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Data kosong (daftar belum ada isi).
/// Warna opsional (null = bawaan): color (ikon & lingkaran, arcane), titleColor (text),
/// messageColor (textDim).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.nightlight_round,
    this.actionLabel,
    this.onAction,
    this.color,
    this.titleColor,
    this.messageColor,
  });
  final String title, message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? color, titleColor, messageColor;
  @override
  Widget build(BuildContext context) => _StateView(
    icon,
    color ?? AppColors.arcane,
    title,
    message,
    actionLabel,
    onAction,
    titleColor: titleColor,
    messageColor: messageColor,
  );
}

/// Gagal memuat. Selalu sediakan retry.
/// Warna opsional (null = bawaan): color (ikon & lingkaran, no), titleColor (text),
/// messageColor (textDim).
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.color,
    this.titleColor,
    this.messageColor,
  });
  final String message;
  final VoidCallback onRetry;
  final Color? color, titleColor, messageColor;
  @override
  Widget build(BuildContext context) => _StateView(
    Icons.bolt_rounded,
    color ?? AppColors.no,
    'Terjadi masalah',
    message,
    'Coba lagi',
    onRetry,
    titleColor: titleColor,
    messageColor: messageColor,
  );
}

enum ToastType { success, error, info }

/// Notifikasi singkat di bawah layar.
/// Warna opsional (null = bawaan): backgroundColor (card), textColor (text),
/// accentColor (garis & ikon; bawaan mengikuti `type`).
class AppToast {
  static void show(
    BuildContext context,
    String message, {
    ToastType type = ToastType.info,
    Color? backgroundColor,
    Color? textColor,
    Color? accentColor,
  }) {
    final (typeColor, icon) = switch (type) {
      ToastType.success => (AppColors.yes, Icons.check_circle_rounded),
      ToastType.error => (AppColors.no, Icons.error_rounded),
      ToastType.info => (AppColors.accent, Icons.auto_awesome),
    };
    final color = accentColor ?? typeColor;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor ?? AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: color),
          ),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  message,
                  style: AppText.body.copyWith(color: textColor),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

/// Konfirmasi aksi berisiko. Mengembalikan true jika dikonfirmasi.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (border),
/// titleColor (text), messageColor (textDim), confirmBackgroundColor / confirmTextColor
/// (tombol konfirmasi; ikut `danger`), cancelTextColor (tombol Batal, primary).
class AppConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Ya',
    bool danger = false,
    Color? backgroundColor,
    Color? borderColor,
    Color? titleColor,
    Color? messageColor,
    Color? confirmBackgroundColor,
    Color? confirmTextColor,
    Color? cancelTextColor,
  }) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: backgroundColor ?? AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: borderColor ?? AppColors.border),
        ),
        title: Text(title, style: AppText.title.copyWith(color: titleColor)),
        content: Text(
          message,
          style: AppText.bodyDim.copyWith(color: messageColor),
        ),
        actions: [
          AppButton(
            label: 'Batal',
            variant: AppButtonVariant.ghost,
            expanded: false,
            foregroundColor: cancelTextColor,
            onPressed: () => Navigator.pop(c, false),
          ),
          AppButton(
            label: confirmLabel,
            variant: danger
                ? AppButtonVariant.danger
                : AppButtonVariant.primary,
            expanded: false,
            backgroundColor: confirmBackgroundColor,
            foregroundColor: confirmTextColor,
            onPressed: () => Navigator.pop(c, true),
          ),
        ],
      ),
    );
    return r ?? false;
  }
}

/// Panel dari bawah (trading, filter, form singkat). Otomatis naik saat keyboard muncul.
/// Warna opsional (null = bawaan tema): backgroundColor (surface), borderColor (border atas),
/// handleColor (garis pegangan, border), titleColor (text), barrierColor (tirai gelap di belakang).
class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    Color? backgroundColor,
    Color? borderColor,
    Color? handleColor,
    Color? titleColor,
    Color? barrierColor,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: backgroundColor,
    barrierColor: barrierColor,
    shape: borderColor == null
        ? null
        : RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            side: BorderSide(color: borderColor),
          ),
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor ?? AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const Gap(AppSpace.lg),
            Text(title, style: AppText.title.copyWith(color: titleColor)),
            const Gap(AppSpace.lg),
            child,
          ],
        ),
      ),
    ),
  );
}

// ============================================================================
// 11. KOMPONEN HALAMAN FITUR (dropdown, kurs, ticker, hero, FAB asisten)
// ============================================================================

class AppDropdownOption<T> {
  const AppDropdownOption(this.value, this.label, {this.hint});
  final T value;
  final String label; // tampil di kolom terpilih
  final String? hint; // keterangan kecil di daftar
}

/// Dropdown bergaya AppTextField.
/// Warna opsional (null = bawaan): fillColor (surface), borderColor (border), labelColor (textDim),
/// textColor (teks pilihan, text), hintColor (keterangan kecil di daftar, textDim),
/// iconColor (panah, textDim), menuColor (latar daftar pilihan, card).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.fillColor,
    this.borderColor,
    this.labelColor,
    this.textColor,
    this.hintColor,
    this.iconColor,
    this.menuColor,
  });
  final List<AppDropdownOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String? label;
  final Color? fillColor, borderColor, labelColor, textColor;
  final Color? hintColor, iconColor, menuColor;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: AppInput.decoration(
      label: label,
      fillColor: fillColor,
      borderColor: borderColor,
      labelColor: labelColor,
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        isDense: true,
        menuMaxHeight: 320,
        dropdownColor: menuColor ?? AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        icon: Icon(Icons.expand_more, color: iconColor ?? AppColors.textDim),
        style: AppText.body.copyWith(color: textColor),
        selectedItemBuilder: (_) => [
          for (final o in options)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                o.label,
                style: AppText.body.copyWith(color: textColor),
              ),
            ),
        ],
        items: [
          for (final o in options)
            DropdownMenuItem<T>(
              value: o.value,
              child: Row(
                children: [
                  Text(
                    o.label,
                    style: AppText.label.copyWith(color: textColor),
                  ),
                  if (o.hint != null) ...[
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        o.hint!,
                        style: AppText.caption.copyWith(color: hintColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}

/// Hanya angka dan satu titik desimal (koma diubah jadi titik); panjang dibatasi.
final _amountFormatter = TextInputFormatter.withFunction((old, v) {
  final t = v.text.replaceAll(',', '.');
  return RegExp(r'^\d{0,12}(\.\d{0,8})?$').hasMatch(t)
      ? v.copyWith(text: t)
      : old;
});

/// Kolom angka + dropdown mata uang. Dipakai berpasangan (A dan B).
/// Warna opsional (null = bawaan; diteruskan ke AppTextField & AppDropdown): fillColor, textColor,
/// labelColor, borderColor, focusedBorderColor (kolom angka), iconColor (panah dropdown), menuColor.
class CurrencyPairField extends StatelessWidget {
  const CurrencyPairField({
    super.key,
    required this.label,
    required this.controller,
    required this.code,
    required this.options,
    required this.onAmount,
    required this.onCode,
    this.fillColor,
    this.textColor,
    this.labelColor,
    this.borderColor,
    this.focusedBorderColor,
    this.iconColor,
    this.menuColor,
  });
  final String label, code;
  final TextEditingController controller;
  final List<AppDropdownOption<String>> options;
  final ValueChanged<String> onAmount, onCode;
  final Color? fillColor, textColor, labelColor, borderColor;
  final Color? focusedBorderColor, iconColor, menuColor;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: AppTextField(
          label: label,
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          formatters: [_amountFormatter],
          onChanged: onAmount,
          fillColor: fillColor,
          textColor: textColor,
          labelColor: labelColor,
          borderColor: borderColor,
          focusedBorderColor: focusedBorderColor,
        ),
      ),
      const SizedBox(width: AppSpace.sm),
      SizedBox(
        width: 116,
        child: AppDropdown<String>(
          options: options,
          value: code,
          onChanged: onCode,
          fillColor: fillColor,
          borderColor: borderColor,
          textColor: textColor,
          iconColor: iconColor,
          menuColor: menuColor,
        ),
      ),
    ],
  );
}

/// Satu baris harga aset kripto. Teks harga sudah diformat pemanggil.
/// Warna opsional (null = bawaan): backgroundColor (transparan), accentColor (lingkaran simbol, accent),
/// symbolColor (text), nameColor (textDim), usdColor (text), idrColor (textDim).
class CryptoTicker extends StatelessWidget {
  const CryptoTicker({
    super.key,
    required this.symbol,
    required this.name,
    required this.usd,
    this.idr,
    this.backgroundColor,
    this.accentColor,
    this.symbolColor,
    this.nameColor,
    this.usdColor,
    this.idrColor,
  });
  final String symbol, name, usd;
  final String? idr;
  final Color? backgroundColor, accentColor, symbolColor;
  final Color? nameColor, usdColor, idrColor;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppColors.accent;
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(AppSpace.xs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: .15),
            ),
            child: FittedBox(
              child: Text(symbol, style: AppText.label.copyWith(color: accent)),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(symbol, style: AppText.body.copyWith(color: symbolColor)),
                Text(name, style: AppText.caption.copyWith(color: nameColor)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(usd, style: AppText.numberSm.copyWith(color: usdColor)),
              if (idr != null)
                Text(idr!, style: AppText.caption.copyWith(color: idrColor)),
            ],
          ),
        ],
      ),
    );
    return backgroundColor == null
        ? row
        : ColoredBox(color: backgroundColor!, child: row);
  }
}

/// Kartu besar untuk satu fitur unggulan (game). Memakai glow: satu per layar.
/// Warna opsional (null = bawaan): backgroundColor (card), accentColor (ikon & kotak ikon, primary),
/// glowColor (garis & cahaya kartu; bila kosong ikut accentColor), titleColor (text),
/// descriptionColor (textDim), tagColor (badge tag, arcane), statBackgroundColor (surface),
/// statLabelColor (textDim), statValueColor (text), buttonColor / buttonTextColor (tombol aksi).
class FeatureHeroCard extends StatelessWidget {
  const FeatureHeroCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.tags = const [],
    this.stats = const [],
    this.backgroundColor,
    this.accentColor,
    this.glowColor,
    this.titleColor,
    this.descriptionColor,
    this.tagColor,
    this.statBackgroundColor,
    this.statLabelColor,
    this.statValueColor,
    this.buttonColor,
    this.buttonTextColor,
  });
  final IconData icon;
  final String title, description, actionLabel;
  final VoidCallback onAction;
  final List<String> tags;
  final List<(String, String)> stats; // (label, nilai)
  final Color? backgroundColor, accentColor, glowColor;
  final Color? titleColor, descriptionColor, tagColor;
  final Color? statBackgroundColor, statLabelColor, statValueColor;
  final Color? buttonColor, buttonTextColor;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppColors.primary;
    return AppCard(
      glow: true,
      glowColor: glowColor ?? accentColor,
      backgroundColor: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.heading.copyWith(color: titleColor),
                    ),
                    if (tags.isNotEmpty) ...[
                      const Gap(AppSpace.xs),
                      Wrap(
                        spacing: AppSpace.xs,
                        runSpacing: AppSpace.xs,
                        children: [
                          for (final t in tags)
                            AppBadge(t, color: tagColor ?? AppColors.arcane),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Gap(AppSpace.md),
          Text(
            description,
            style: AppText.bodyDim.copyWith(color: descriptionColor),
          ),
          if (stats.isNotEmpty) ...[
            const Gap(AppSpace.md),
            Row(
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.md),
                      decoration: BoxDecoration(
                        color: statBackgroundColor ?? AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stats[i].$1,
                            style: AppText.caption.copyWith(
                              color: statLabelColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            stats[i].$2,
                            style: AppText.number.copyWith(
                              color: statValueColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          const Gap(AppSpace.lg),
          AppButton(
            label: actionLabel,
            icon: Icons.play_arrow_rounded,
            onPressed: onAction,
            backgroundColor: buttonColor,
            foregroundColor: buttonTextColor,
          ),
        ],
      ),
    );
  }
}

/// Tombol melayang asisten AI: gambar bulat dengan glow tipis.
/// Warna opsional (null = bawaan): backgroundColor (card), borderColor (primary),
/// glowColor (cahaya; bila kosong ikut borderColor), iconColor (ikon fallback, primary).
class AssistantFab extends StatelessWidget {
  const AssistantFab({
    super.key,
    required this.onTap,
    this.image = 'assets/gambar/logo_chatbot.png',
    this.label = 'Ramala AI',
    this.backgroundColor,
    this.borderColor,
    this.glowColor,
    this.iconColor,
  });
  final VoidCallback onTap;
  final String image, label;
  final Color? backgroundColor, borderColor, glowColor, iconColor;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: backgroundColor ?? AppColors.card,
            border: Border.all(
              color: borderColor ?? AppColors.primary,
              width: 1.5,
            ),
            boxShadow: AppColors.glow(
              glowColor ?? borderColor ?? AppColors.primary,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.smart_toy_outlined,
                color: iconColor ?? AppColors.primary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
