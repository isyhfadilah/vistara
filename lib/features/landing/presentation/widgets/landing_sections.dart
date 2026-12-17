import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/domain/destination.dart';
import '../../../destinations/presentation/widgets/poster_destination_card.dart';

/// 1. Editorial Asymmetric Story Spread (ref: Aman / Kinfolk / NatGeo).
/// Memecah ritme kotak simetris dengan spread majalah: foto besar + narasi lega.
class EditorialStorySpread extends StatelessWidget {
  const EditorialStorySpread({
    required this.destination,
    required this.isDesktop,
    required this.onOpenDestination,
    required this.onReserve,
    super.key,
  });

  final Destination destination;
  final bool isDesktop;
  final VoidCallback onOpenDestination;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    final photo = GestureDetector(
      onTap: onOpenDestination,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AspectRatio(
          aspectRatio: isDesktop ? 4 / 3 : 16 / 10,
          child: destination.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: destination.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: AppColors.surfaceSubtle),
                  errorWidget: (_, _, _) =>
                      Container(color: AppColors.surfaceSubtle),
                )
              : Container(color: AppColors.surfaceSubtle),
        ),
      ),
    );

    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 24, height: 2.5, color: AppColors.secondary),
            const SizedBox(width: 10),
            const Text('SOROTAN MINGGU INI', style: AppTypography.eyebrow),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          destination.name,
          style: AppTypography.displaySection(isDesktop: isDesktop),
        ),
        const SizedBox(height: 8),
        Text(
          destination.location,
          style: TextStyle(
            fontSize: isDesktop ? 16 : 14.5,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          destination.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.7,
            fontSize: isDesktop ? 16 : 14.5,
          ),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border),
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TIKET MASUK',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRupiah(destination.price)} / orang',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KATEGORI',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      destination.category,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: onReserve,
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              iconAlignment: IconAlignment.end,
              label: const Text('Pesan Kunjungan'),
            ),
            TextButton(
              onPressed: onOpenDestination,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Baca Detail Lengkap →',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 5, child: photo),
          const SizedBox(width: 48),
          Expanded(flex: 5, child: story),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        photo,
        const SizedBox(height: 28),
        story,
      ],
    );
  }
}

/// 2. Editorial Magazine Gallery dengan tab bergaris bawah Terracotta Coral.
/// Foto bersih tanpa teks bertumpuk; tipografi editorial tenang di bawah foto.
class EditorialGallerySection extends StatefulWidget {
  const EditorialGallerySection({
    required this.destinations,
    required this.savedIds,
    required this.isDesktop,
    required this.onOpenDestination,
    required this.onToggleSave,
    required this.onViewAll,
    super.key,
  });

  final List<Destination> destinations;
  final Set<String> savedIds;
  final bool isDesktop;
  final ValueChanged<Destination> onOpenDestination;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onViewAll;

  @override
  State<EditorialGallerySection> createState() =>
      _EditorialGallerySectionState();
}

class _EditorialGallerySectionState extends State<EditorialGallerySection> {
  String _selectedCategory = 'Semua';

  static const _categories = <String>['Semua', 'Gunung', 'Pantai', 'Budaya'];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'Semua'
        ? widget.destinations
        : widget.destinations
              .where((d) => d.category == _selectedCategory)
              .toList();
    final isDesktop = widget.isDesktop;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Editorial Section Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('KURASI NUSANTARA', style: AppTypography.eyebrow),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      style: AppTypography.displaySection(isDesktop: isDesktop),
                      children: [
                        const TextSpan(text: 'Pilih '),
                        TextSpan(
                          text: 'rute perjalananmu.',
                          style: AppTypography.sectionAccent(
                            isDesktop: isDesktop,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: widget.onViewAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
              ),
              child: const Text('Semua Destinasi →'),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // Editorial Underline Category Tabs (bukan chip generik)
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in _categories) ...[
                  _UnderlineCategoryTab(
                    label: cat,
                    selected: _selectedCategory == cat,
                    onTap: () => setState(() => _selectedCategory = cat),
                  ),
                  const SizedBox(width: 28),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),

        // Borderless Magazine Grid with Smooth Category Cross-Fade
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: filtered.isEmpty
              ? Padding(
                  key: ValueKey('empty-$_selectedCategory'),
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          'Belum ada destinasi di kategori ini.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _selectedCategory = 'Semua'),
                          child: const Text('Tampilkan Semua'),
                        ),
                      ],
                    ),
                  ),
                )
              : LayoutBuilder(
                  key: ValueKey('grid-$_selectedCategory'),
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final crossAxisCount = maxW >= 900
                        ? 3
                        : maxW >= 580
                        ? 2
                        : 1;
                    final spacing = isDesktop ? 24.0 : 18.0;
                    final itemWidth =
                        (maxW - (crossAxisCount - 1) * spacing) /
                        crossAxisCount;
                    final cardHeight = (itemWidth * 1.22).clamp(340.0, 440.0);

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: 26,
                        mainAxisExtent: cardHeight,
                      ),
                      itemBuilder: (context, index) {
                        final dest = filtered[index];
                        return PosterDestinationCard(
                          destination: dest,
                          isSaved: widget.savedIds.contains(dest.id),
                          onTap: () => widget.onOpenDestination(dest),
                          onToggleSave: () => widget.onToggleSave(dest.id),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _UnderlineCategoryTab extends StatelessWidget {
  const _UnderlineCategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 220),
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontFamilyFallback: AppTypography.fontFallback,
            fontSize: 14.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

/// 3. Full-Bleed Signature Terracotta Coral Band (#D95D39).
/// Momen ikonik khas Vistara yang membuat warna brand langsung melekat di ingatan,
/// dilengkapi kalkulator estimasi kunjungan real-time.
class SignatureTerracottaBand extends StatefulWidget {
  const SignatureTerracottaBand({
    required this.destinations,
    required this.isDesktop,
    required this.onReserve,
    required this.onOpenDetail,
    super.key,
  });

  final List<Destination> destinations;
  final bool isDesktop;
  final ValueChanged<Destination> onReserve;
  final ValueChanged<Destination> onOpenDetail;

  @override
  State<SignatureTerracottaBand> createState() =>
      _SignatureTerracottaBandState();
}

class _SignatureTerracottaBandState extends State<SignatureTerracottaBand> {
  int _selectedIndex = 0;
  int _people = 1;

  @override
  Widget build(BuildContext context) {
    final items = widget.destinations.take(4).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    final selected = items[_selectedIndex.clamp(0, items.length - 1)];
    final total = selected.price * _people;
    final isDesktop = widget.isDesktop;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/branding/vistara_logo_white.png',
          height: 26,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 22),
        Text.rich(
          TextSpan(
            style: AppTypography.displaySection(
              isDesktop: isDesktop,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: 'Rencanakan kunjunganmu,\n'),
              TextSpan(
                text: 'tanpa menunggu nanti.',
                style: AppTypography.sectionAccent(
                  isDesktop: isDesktop,
                  color: AppColors.secondaryLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'Pilih destinasi favorit, tentukan jumlah rombongan (1–100 orang), dan lihat estimasi total tiket secara langsung.',
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(items.length, (i) {
            final active = i == _selectedIndex;
            return Material(
              color: active
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () => setState(() => _selectedIndex = i),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 9,
                  ),
                  child: Text(
                    items[i].name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.primaryDark : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );

    final ticketCard = Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF161311).withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Ticket Photo Header Strip + VISTARA PASS Stamp
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: SizedBox(
              height: 124,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: selected.imageUrl != null
                        ? CachedNetworkImage(
                            key: ValueKey('ticket-${selected.id}'),
                            imageUrl: selected.imageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (_, _) =>
                                Container(color: AppColors.darkCanvas),
                            errorWidget: (_, _, _) =>
                                Container(color: AppColors.darkCanvas),
                          )
                        : Container(
                            key: const ValueKey('ticket-fallback'),
                            color: AppColors.darkCanvas,
                          ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.35, 0.72, 1.0],
                        colors: [
                          Color(0x80161311),
                          Color(0x66161311),
                          Color(0xCC161311),
                          Color(0xF2161311),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 18,
                    right: 18,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: const Text(
                            'VISTARA PASS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          'NO. 0${_selectedIndex + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selected.location.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: AppColors.secondaryLight,
                            shadows: [
                              Shadow(
                                color: Color(0xB3000000),
                                blurRadius: 8,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle().copyWith(
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(
                                color: Color(0xB3000000),
                                blurRadius: 12,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Ticket Body: Metadata + Stepper
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 26 : 20,
              20,
              isDesktop ? 26 : 20,
              18,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TicketMetaCell(
                        label: 'KATEGORI',
                        value: selected.category,
                      ),
                    ),
                    Expanded(
                      child: _TicketMetaCell(
                        label: 'TIKET / ORANG',
                        value: formatRupiah(selected.price),
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Jumlah Pengunjung',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Fleksibel 1–100 orang',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StepperCircleButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Kurangi',
                            onPressed: _people > 1
                                ? () => setState(() => _people--)
                                : null,
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '$_people',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          _StepperCircleButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Tambah',
                            primary: true,
                            onPressed: _people < 100
                                ? () => setState(() => _people++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Iconic Ticket Perforation Line + Terracotta Semicircle Notches
          const _TicketPerforationRow(notchColor: AppColors.primary),

          // 4. Ticket Stub: Right-Aligned Total + Primary CTA
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 26 : 20,
              16,
              isDesktop ? 26 : 20,
              22,
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ESTIMASI TOTAL',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.3,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$_people orang · transparan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.2),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        formatRupiah(total),
                        key: ValueKey(total),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppTypography.priceLarge(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => widget.onReserve(selected),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Buat Reservasi Sekarang'),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => widget.onOpenDetail(selected),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: const Text('Lihat Detail Destinasi'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.sectionY(isDesktop),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.pageX(isDesktop),
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: leftColumn),
                      const SizedBox(width: 56),
                      Expanded(flex: 5, child: ticketCard),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      leftColumn,
                      const SizedBox(height: 32),
                      ticketCard,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _TicketMetaCell extends StatelessWidget {
  const _TicketMetaCell({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StepperCircleButton extends StatelessWidget {
  const _StepperCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.primary = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: !enabled
            ? AppColors.border
            : primary
            ? AppColors.primary
            : Colors.white,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 18,
              color: !enabled
                  ? AppColors.textMuted
                  : primary
                  ? Colors.white
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketPerforationRow extends StatelessWidget {
  const _TicketPerforationRow({required this.notchColor});

  final Color notchColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 24,
            decoration: BoxDecoration(
              color: notchColor,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: CustomPaint(
                painter: _DashedLinePainter(color: AppColors.border),
                size: const Size(double.infinity, 1.5),
              ),
            ),
          ),
          Container(
            width: 12,
            height: 24,
            decoration: BoxDecoration(
              color: notchColor,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashSpace = 5.0;
    var startX = 0.0;
    final y = size.height / 2;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, y),
        Offset((startX + dashWidth).clamp(0, size.width), y),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 4. Full-Bleed Warm Espresso Editorial Footer (#161311).
class EditorialDarkFooter extends StatelessWidget {
  const EditorialDarkFooter({
    required this.isDesktop,
    required this.onExplore,
    required this.onReservations,
    required this.onLogin,
    super.key,
  });

  final bool isDesktop;
  final VoidCallback onExplore;
  final VoidCallback onReservations;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.darkCanvas,
      padding: EdgeInsets.symmetric(
        vertical: isDesktop ? AppSpacing.xxxl : AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.pageX(isDesktop),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/branding/vistara_logo_white.png',
                              height: 26,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Jelajah destinasi, atur kunjunganmu.\nKatalog wisata & reservasi Nusantara.',
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.68),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _DarkFooterColumn(
                        title: 'NAVIGASI',
                        links: [
                          ('Jelajah Destinasi', onExplore),
                          ('Reservasi Saya', onReservations),
                          ('Masuk Akun', onLogin),
                        ],
                      ),
                      const SizedBox(width: 64),
                      _DarkFooterColumn(
                        title: 'VISTARA',
                        links: [
                          ('Kelompok 4 · Mobile Community', onExplore),
                          ('Web & Android', onExplore),
                        ],
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/branding/vistara_logo_white.png',
                        height: 26,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Jelajah destinasi, atur kunjunganmu.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: onExplore,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Jelajah'),
                          ),
                          TextButton(
                            onPressed: onReservations,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Reservasi'),
                          ),
                          TextButton(
                            onPressed: onLogin,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondaryLight,
                            ),
                            child: const Text('Masuk'),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 36),
                Divider(color: Colors.white.withValues(alpha: 0.14)),
                const SizedBox(height: 20),
                Text(
                  '© 2026 Vistara · Mobile Community Solution (Kelompok 4)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DarkFooterColumn extends StatelessWidget {
  const _DarkFooterColumn({
    required this.title,
    required this.links,
  });

  final String title;
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: AppColors.secondaryLight,
          ),
        ),
        const SizedBox(height: 14),
        for (final (label, onTap) in links)
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
