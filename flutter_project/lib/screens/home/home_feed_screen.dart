import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../../models/listing.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../data/api_client.dart';
import '../../data/feed_controller.dart';
import '../../data/opportunity_controller.dart';
import '../../models/opportunity_insight.dart';
import '../../widgets/cards/feed_post_card.dart';
import '../../widgets/cards/opportunity_card.dart';
import '../../widgets/cards/service_feed_card.dart';
import '../../widgets/feedback/neuralbiz_empty_state.dart';
import '../../widgets/feedback/neuralbiz_error_state.dart';
import '../../widgets/feedback/neuralbiz_loading.dart';
import '../../widgets/home/home_category_selector.dart';
import '../../widgets/home/home_header.dart';
import '../../widgets/home/home_search_bar.dart';
import '../app_shell.dart';
import '../market/product_details_screen.dart';
import '../market/service_details_screen.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _search = '';

  void _onAppTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    AppShell.selectedIndex.addListener(_onAppTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadController(_controllerForIndex(_tabController.index));
      final opportunities = context.read<OpportunityController>();
      if (opportunities.insights.isEmpty && !opportunities.isLoading) {
        opportunities.loadInitial();
      }
    });
  }

  @override
  void dispose() {
    AppShell.selectedIndex.removeListener(_onAppTabChanged);
    _searchDebounce?.cancel();
    _searchController.dispose();
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _loadController(_controllerForIndex(_tabController.index));
  }

  FeedController _controllerForIndex(int index) {
    switch (index) {
      case 1:
        return context.read<BusinessFeedController>();
      case 2:
        return context.read<AgricultureFeedController>();
      default:
        return context.read<FeedController>();
    }
  }

  void _loadController(FeedController controller) {
    if (!controller.hasLoaded && !controller.isLoading) {
      controller.loadInitialFeed();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _search = value.trim().toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeuralBizColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeHeader(
              onMessages: () => _showUnavailable('Messages are coming soon.'),
              onCart: () => AppShell.selectedIndex.value = 2,
            ),
            HomeSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onFilter: () => _showUnavailable('More filters are coming soon.'),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: HomeCategorySelector(
                controller: _tabController,
                onSelected: (index) =>
                    _loadController(_controllerForIndex(index)),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _FeedTab(
                    controller: context.read<FeedController>(),
                    search: _search,
                    showOpportunities: true,
                    isVisible: AppShell.selectedIndex.value == 0,
                    onProductTap: _openProduct,
                  ),
                  _FeedTab(
                    controller: context.read<BusinessFeedController>(),
                    search: _search,
                    isVisible: AppShell.selectedIndex.value == 0,
                    onProductTap: _openProduct,
                  ),
                  _FeedTab(
                    controller: context.read<AgricultureFeedController>(),
                    search: _search,
                    isVisible: AppShell.selectedIndex.value == 0,
                    onProductTap: _openProduct,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openProduct(FeedPost post) {
    final product = post.product;
    final service = post.service;
    final media = post.media;
    if (product == null && service == null) return;

    final listing = Listing(
      id: product?.id ?? service?.id ?? post.id,
      type: service == null ? ListingType.product : ListingType.service,
      sector: post.vertical == 'AGRICULTURE'
          ? Sector.agriculture
          : Sector.business,
      category: product?.category ?? service?.category ?? 'GENERAL',
      title: product?.name ?? service?.name ?? 'Listing',
      description: product?.description ?? service?.description ?? '',
      price: product?.price ?? double.tryParse(service?.price ?? ''),
      priceNegotiable: false,
      priceUnit: null,
      quantityAvailable: null,
      county: product?.location ?? service?.location ?? '',
      location:
          product?.location ?? service?.location ?? post.author.location ?? '',
      imageUrls: post.isVideo || post.mediaUrl == null
          ? const []
          : [post.mediaUrl!],
      videoUrl: post.isVideo
          ? (media == null
                ? post.mediaUrl
                : media['hlsUrl'] as String? ?? post.mediaUrl)
          : null,
      status: ListingStatus.active,
      owner: ListingOwner(
        id: post.author.id,
        displayName: post.author.fullName,
      ),
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
      videoStatus: media == null ? null : media['status'] as String?,
      videoThumbnailUrl: post.thumbnailUrl,
      videoAssetId: post.isVideo && media != null
          ? media['id'] as String?
          : null,
      mediaAssetIds: media != null && media['id'] is String
          ? [media['id'] as String]
          : const [],
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => service == null
            ? ProductDetailsScreen(listing: listing)
            : ServiceDetailsScreen(listing: listing),
      ),
    );
  }

  void _showUnavailable(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _FeedTab extends StatefulWidget {
  const _FeedTab({
    required this.controller,
    required this.search,
    required this.onProductTap,
    required this.isVisible,
    this.showOpportunities = false,
  });

  final FeedController controller;
  final String search;
  final bool showOpportunities;
  final bool isVisible;
  final ValueChanged<FeedPost> onProductTap;

  @override
  State<_FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<_FeedTab> with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;
  bool _isScrolling = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 600 &&
        widget.controller.hasNextPage &&
        !widget.controller.isLoadingMore) {
      widget.controller.loadMoreFeed();
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final posts = _filterPosts(widget.controller.posts, widget.search);
        if (widget.controller.isLoading && posts.isEmpty) {
          if (widget.controller.isWarmingUp) {
            return const NeuralBizServerWakingState();
          }
          return const Center(child: NeuralBizLoading());
        }
        if (widget.controller.hasError && posts.isEmpty) {
          return NeuralBizErrorState(
            title: 'Feed unavailable',
            message: widget.controller.errorMessage ?? 'Failed to load feed.',
            technicalCode: widget.controller.errorCode,
            onRetry: widget.controller.loadInitialFeed,
          );
        }
        final opportunities = widget.showOpportunities
            ? context.watch<OpportunityController>()
            : null;
        final insights =
            opportunities?.insights ?? const <OpportunityInsight>[];

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            final scrolling =
                notification is ScrollStartNotification ||
                (notification is UserScrollNotification &&
                    notification.direction != ScrollDirection.idle);
            final stopped =
                notification is ScrollEndNotification ||
                (notification is UserScrollNotification &&
                    notification.direction == ScrollDirection.idle);
            if (scrolling && !_isScrolling) {
              setState(() => _isScrolling = true);
            } else if (stopped && _isScrolling) {
              setState(() => _isScrolling = false);
            }
            return false;
          },
          child: RefreshIndicator(
            color: NeuralBizColors.brandPrimary,
            backgroundColor: NeuralBizColors.backgroundSurface,
            onRefresh: widget.controller.refreshFeed,
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                if (posts.isEmpty && insights.isEmpty)
                  const SizedBox(
                    height: 300,
                    child: NeuralBizEmptyState(
                      title: 'Your feed is getting ready',
                      message:
                          'Explore the market and connect with businesses.',
                    ),
                  ),
                for (final edge in posts) ...[
                  _buildPost(edge.node),
                  const SizedBox(height: 14),
                ],
                if (widget.showOpportunities) ...[
                  _buildOpportunityHeading(),
                  const SizedBox(height: 10),
                  if (insights.isEmpty && opportunities?.error != null)
                    _buildUnavailableOpportunity(opportunities!)
                  else if (insights.isEmpty &&
                      (opportunities?.isLoading ?? false))
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 22),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          NeuralBizLoading(size: 22, strokeWidth: 2),
                          SizedBox(width: 10),
                          Text(
                            'Finding opportunities...',
                            style: TextStyle(
                              color: NeuralBizColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (insights.isEmpty)
                    const OpportunityCard.mock()
                  else
                    for (final insight in insights.take(3)) ...[
                      OpportunityCard.fromInsight(
                        insight: insight,
                        onTap: () => AppShell.selectedIndex.value = 3,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
                if (widget.controller.isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (widget.controller.hasError && posts.isNotEmpty)
                  Column(
                    children: [
                      Text(
                        widget.controller.errorMessage ??
                            'Could not refresh the feed.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: NeuralBizColors.textSecondary,
                        ),
                      ),
                      if (widget.controller.errorCode case final code?)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            code,
                            style: const TextStyle(
                              color: NeuralBizColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      TextButton(
                        onPressed: widget.controller.refreshFeed,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnavailableOpportunity(OpportunityController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: NeuralBizColors.backgroundSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NeuralBizColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Opportunity insights unavailable',
            style: TextStyle(
              color: NeuralBizColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            controller.errorMessage ??
                'We could not load opportunity insights.',
            style: const TextStyle(color: NeuralBizColors.textSecondary),
          ),
          if (controller.errorCode case final code?) ...[
            const SizedBox(height: 5),
            Text(
              code,
              style: const TextStyle(
                color: NeuralBizColors.textMuted,
                fontSize: 11,
              ),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: controller.refresh,
              child: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPost(FeedPost post) {
    if (post.type.toUpperCase() == 'SERVICE' && post.service != null) {
      return ServiceFeedCard(
        post: post,
        onLike: _notConnected,
        onComment: _notConnected,
        onShare: _notConnected,
        onSave: _notConnected,
        onViewService: () => widget.onProductTap(post),
        onContactProvider: () => widget.onProductTap(post),
        isActive: widget.isVisible && !_isScrolling,
      );
    }
    return FeedPostCard(
      post: post,
      onLike: _notConnected,
      onComment: _notConnected,
      onShare: _notConnected,
      onSave: _notConnected,
      onProductTap: () => widget.onProductTap(post),
      isActive: widget.isVisible && !_isScrolling,
    );
  }

  Widget _buildOpportunityHeading() {
    return const Padding(
      padding: EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Text(
            'Opportunities for you',
            style: TextStyle(
              color: NeuralBizColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Spacer(),
          Icon(Icons.auto_awesome, color: Color(0xFFA78BFA), size: 20),
        ],
      ),
    );
  }

  List<PostEdge> _filterPosts(List<PostEdge> posts, String query) {
    return posts.where((edge) {
      final post = edge.node;
      if (post.type.toUpperCase() == 'SERVICE') {
        final videoStatus = post.media?['status']?.toString().toUpperCase();
        if (!post.isVideo || videoStatus != 'READY') return false;
      }
      if (query.isEmpty) return true;
      final values = [
        post.caption,
        post.author.fullName,
        post.author.location,
        post.offering?['title']?.toString(),
        post.service?.name,
        post.service?.category,
        post.product?.name,
        post.product?.category,
      ];
      return values.any(
        (value) => value != null && value.toLowerCase().contains(query),
      );
    }).toList();
  }

  void _notConnected() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'This action will be available when engagement is connected.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
