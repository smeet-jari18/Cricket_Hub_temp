import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/booking_text.dart';
import '../../core/label_text.dart';
import '../../models/ground_model.dart';
import '../../models/review_model.dart';
import '../../services/ground_service.dart';
import '../../services/review_service.dart';
import '../../widgets/rating_stars.dart';
import 'ground_calendar_screen.dart';
import '../../l10n/generated/app_localizations.dart';

/// Ground detail screen with 4 tabs: Overview, Calendar, Reviews, Location.
class GroundDetailScreen extends StatefulWidget {
  const GroundDetailScreen({super.key, required this.groundId});

  static const String route = '/grounds/detail';
  final String groundId;

  @override
  State<GroundDetailScreen> createState() => _GroundDetailScreenState();
}

class _GroundDetailScreenState extends State<GroundDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 4, vsync: this);
  Ground? _ground;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final service = context.read<GroundService>();
      final g = await service.getGround(widget.groundId);
      if (!mounted) return;
      setState(() {
        _ground = g;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'load';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _ground == null
              ? _loadFailed(context)
              : _buildContent(context),
      bottomNavigationBar: _ground == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        // Without this the column asks for the full screen
                        // height and the bar swallows the whole page.
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.hourlyRate(_ground!.priceWeekdayHourly),
                              style: Theme.of(context).textTheme.titleLarge),
                          Text(l10n.weekdayAndPitch(pitchTypeText(l10n, _ground!.pitchType)),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          GroundCalendarScreen.route,
                          arguments: _ground!,
                        ),
                        icon: const Icon(Icons.event_available_rounded, size: 18),
                        label: Text(l10n.book_this_ground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _loadFailed(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BackButton(onPressed: () => Navigator.maybePop(context)),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded,
                        size: 48, color: AppTheme.textSecondary),
                    const SizedBox(height: 12),
                    Text(l10n.bkCouldNotLoadGround,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _error = null;
                        });
                        _load();
                      },
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Puts the ground's name, address and price on the clipboard so it can be
  /// pasted into any chat.
  Future<void> _copyGroundDetails(Ground g) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = [
      g.name,
      [g.address, g.city].where((part) => part.isNotEmpty).join(', '),
      l10n.hourlyRate(g.priceWeekdayHourly),
    ].where((line) => line.isNotEmpty).join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.bkGroundDetailsCopied)),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = _ground!;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(background: _heroCarousel(g)),
          actions: [
            IconButton(
                tooltip: l10n.share,
                onPressed: () => _copyGroundDetails(g),
                icon: const Icon(Icons.ios_share_rounded)),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(g.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                    ),
                    if (g.verified)
                      const Icon(Icons.verified_rounded,
                          color: Color(0xFF0EA5E9), size: 20),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${g.city} • ${g.address}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Color(0xFFFFB400), size: 18),
                    const SizedBox(width: 4),
                    Text(g.avgRating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (g.reviewCount > 0)
                      Text('  ${l10n.bkReviewCount(g.reviewCount)}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _TabBarDelegate(_tab),
        ),
        SliverFillRemaining(
          child: TabBarView(
            controller: _tab,
            children: [
              OverviewTab(ground: g),
              CalendarTab(ground: g),
              ReviewsTab(ground: g),
              LocationTab(ground: g),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroCarousel(Ground g) {
    final urls = g.photos.isNotEmpty
        ? g.photos
        : (g.coverPhotoUrl.isNotEmpty ? [g.coverPhotoUrl] : <String>[]);
    if (urls.isEmpty) {
      return Container(
        color: AppTheme.surfaceSoft,
        child: const Center(
          child: Icon(Icons.sports_cricket_rounded,
              size: 80, color: AppTheme.textSecondary),
        ),
      );
    }
    return PageView.builder(
      itemCount: urls.length,
      itemBuilder: (_, i) => CachedNetworkImage(
        imageUrl: urls[i],
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: AppTheme.surfaceSoft),
        errorWidget: (_, __, ___) => Container(
          color: AppTheme.surfaceSoft,
          child: const Icon(Icons.sports_cricket_rounded,
              size: 80, color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabController);
  final TabController tabController;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppTheme.background,
      child: TabBar(
        controller: tabController,
        indicatorColor: AppTheme.primary,
        labelColor: AppTheme.primary,
        unselectedLabelColor: AppTheme.textSecondary,
        // Four tabs on a narrow phone: let the labels shrink, not clip.
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        tabs: [
          Tab(child: FittedBox(child: Text(l10n.bkTabOverview))),
          Tab(child: FittedBox(child: Text(l10n.bkTabCalendar))),
          Tab(child: FittedBox(child: Text(l10n.bkTabReviews))),
          Tab(child: FittedBox(child: Text(l10n.location))),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 48;
  @override
  double get minExtent => 48;
  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabController != tabController;
}

class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.ground});
  final Ground ground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(l10n.amenities, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        if (ground.amenities.isEmpty)
          Text(l10n.no_amenities_listed,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.textSecondary))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ground.amenities
                .map((a) => Chip(
                      avatar: const Icon(Icons.check_circle_outline,
                          size: 14, color: AppTheme.primary),
                      label: Text(amenityText(l10n, a)),
                      backgroundColor: AppTheme.primaryContainer,
                    ))
                .toList(),
          ),
        const SizedBox(height: 20),
        Text(l10n.pricing, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _priceLine(context, l10n.weekday_rate_per_hour,
                    '₹${ground.priceWeekdayHourly}'),
                const Divider(height: 24),
                _priceLine(context, l10n.weekend_rate_per_hour,
                    '₹${ground.priceWeekendHourly}'),
                if (ground.priceFullDay > 0) ...[
                  const Divider(height: 24),
                  _priceLine(
                      context, l10n.full_day_rate, '₹${ground.priceFullDay}'),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _metaRow(l10n.opens, ground.openTime),
        _metaRow(l10n.closes, ground.closeTime),
        _metaRow(l10n.slot_length, durationText(l10n, ground.slotDurationMinutes)),
      ],
    );
  }

  Widget _priceLine(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textSecondary)),
        ),
        const SizedBox(width: 12),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class CalendarTab extends StatelessWidget {
  const CalendarTab({super.key, required this.ground});
  final Ground ground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Scrolls, because on a short phone the room under the photo and the
    // tabs is smaller than this message.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_available_rounded,
                size: 64, color: AppTheme.primary),
            const SizedBox(height: 12),
            Text(l10n.pick_your_slot,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.pickSlotHelp,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                GroundCalendarScreen.route,
                arguments: ground,
              ),
              child: Text(l10n.open_calendar),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewsTab extends StatelessWidget {
  const ReviewsTab({super.key, required this.ground});

  final Ground ground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<Review>>(
      stream: context.read<ReviewService>().groundReviewsStream(ground.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reviews = snapshot.data ?? const <Review>[];
        if (reviews.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.reviews_outlined,
                      size: 64, color: AppTheme.textSecondary),
                  const SizedBox(height: 8),
                  Text(l10n.no_reviews_yet,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    ground.reviewCount > 0
                        ? l10n.bkRatingsNoText(ground.reviewCount)
                        : l10n.bkReviewsAfterBooking,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reviews.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = reviews[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        RatingStars(rating: r.rating.toDouble(), size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            r.reviewerName.isEmpty
                                ? l10n.menuPlayer
                                : r.reviewerName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (r.createdAt != null)
                          Text(
                            formatLocalized(
                                context, 'd MMM yyyy', r.createdAt!),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    if (r.text.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        r.text,
                        style: const TextStyle(fontSize: 13, height: 1.45),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class LocationTab extends StatelessWidget {
  const LocationTab({super.key, required this.ground});
  final Ground ground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.address, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading:
                  const Icon(Icons.location_on_rounded, color: AppTheme.primary),
              title: Text(ground.address),
              subtitle: Text(ground.city),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final address = [ground.address, ground.city]
                  .where((part) => part.isNotEmpty)
                  .join(', ');
              await Clipboard.setData(ClipboardData(text: address));
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.bkAddressCopied)),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(l10n.bkCopyAddress),
          ),
        ],
      ),
    );
  }
}