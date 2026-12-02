import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/auth_controller.dart';
import '../../data/market_repository.dart';
import '../../models/listing.dart';
import '../../widgets/feedback/neuralbiz_empty_state.dart';
import '../../widgets/feedback/neuralbiz_error_state.dart';
import '../../widgets/feedback/neuralbiz_loading.dart';
import '../../widgets/feedback/neuralbiz_shimmer.dart';
import '../../widgets/cards/product_card.dart';
import '../../widgets/service_card.dart';
import '../../widgets/neuralbiz_transitions.dart';
import 'create_listing_screen.dart';
import 'product_details_screen.dart';
import 'requests_screen.dart';
import 'service_details_screen.dart';
import 'offer_service_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  int selectedSector = 0;
  int selectedCategory = 0;

  final List<String> sectors = const ['All', 'Agriculture', 'Business'];
  final List<_MarketCategory> categories = const [
    _MarketCategory('Products', Icons.shopping_bag_outlined),
    _MarketCategory('Services', Icons.handyman_outlined),
    _MarketCategory('Requests', Icons.assignment_outlined),
    _MarketCategory('Nearby', Icons.location_on_outlined),
    _MarketCategory('Trending', Icons.local_fire_department_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWithCurrentControls();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _loadWithCurrentControls(search: _searchController.text.trim());
    });
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 500) {
      context.read<MarketRepository>().loadMore();
    }
  }

  void _onListingPublished(Listing listing) {
    final filter = ListingFilter(type: listing.type, sector: listing.sector);
    setState(() {
      selectedCategory = listing.type == ListingType.service ? 1 : 0;
      selectedSector = listing.sector == Sector.agriculture ? 1 : 2;
      _searchController.clear();
    });
    _searchDebounce?.cancel();
    final repository = context.read<MarketRepository>();
    repository.insert(listing, filter: filter);
    repository.setFilter(filter);
  }

  void _loadWithCurrentControls({String? search}) {
    final filter = ListingFilter(
      sector: selectedSector == 0 ? null : Sector.values[selectedSector - 1],
      type: selectedCategory == 0
          ? ListingType.product
          : selectedCategory == 1
          ? ListingType.service
          : null,
      search: search ?? _searchController.text.trim(),
    );
    context.read<MarketRepository>().setFilter(filter);
  }

  Future<void> _refresh() => context.read<MarketRepository>().refresh();

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<MarketRepository>();
    final currentUserId = context.watch<AuthController>().currentUserId;
    final showingRequests = selectedCategory == 2;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: const Color(0xFF22C55E),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(child: _buildSectorFilters()),
              SliverToBoxAdapter(child: _buildCategoryBar()),
              if (showingRequests)
                const SliverToBoxAdapter(child: RequestsScreen(embedded: true))
              else ...[
                const SliverToBoxAdapter(child: _FeaturedHeader()),
                if (repository.isLoading && repository.items.isEmpty)
                  if (repository.isWarmingUp)
                    const SliverToBoxAdapter(
                      child: SizedBox(
                        height: 220,
                        child: NeuralBizServerWakingState(),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (_, _) => const _SkeletonCard(),
                          childCount: 6,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.67,
                            ),
                      ),
                    )
                else if (repository.error != null && repository.items.isEmpty)
                  SliverToBoxAdapter(
                    child: NeuralBizErrorState(
                      title: 'Market listings unavailable',
                      message:
                          repository.errorMessage ??
                          'We could not load market listings.',
                      technicalCode: repository.errorCode,
                      onRetry: repository.refresh,
                    ),
                  )
                else if (repository.items.isEmpty)
                  const SliverToBoxAdapter(
                    child: NeuralBizEmptyState(
                      title: 'No market listings yet',
                      message: 'Products and services will appear here.',
                      icon: Icons.storefront_outlined,
                    ),
                  )
                else ...[
                  _buildListingGrid(repository, currentUserId),
                  if (repository.error != null)
                    SliverToBoxAdapter(
                      child: NeuralBizErrorState(
                        title: 'Could not load more listings',
                        message: repository.errorMessage,
                        technicalCode: repository.errorCode,
                        onRetry: repository.refresh,
                      ),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push<Listing>(
            context,
            NeuralBizTransitions.modal(const CreateListingScreen()),
          ).then((result) {
            if (!mounted) return;
            if (result != null) {
              _onListingPublished(result);
            } else {
              repository.refresh();
            }
          });
        },
        backgroundColor: const Color(0xFF22C55E),
        child: const Icon(Icons.add, color: Colors.black, size: 31),
      ),
    );
  }

  Widget _buildHeader() => const Padding(
    padding: EdgeInsets.fromLTRB(20, 14, 16, 12),
    child: Row(
      children: [
        Text(
          'NeuralBiz',
          style: TextStyle(
            color: Colors.white,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        Spacer(),
        Text(
          'Market',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Spacer(),
        Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 27),
      ],
    ),
  );

  Widget _buildSearchBar() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: TextField(
      controller: _searchController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Search products and services',
        hintStyle: const TextStyle(color: Colors.white54),
        prefixIcon: const Icon(Icons.search, color: Colors.white60),
        filled: true,
        fillColor: const Color(0xFF0A0F1C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  Widget _buildSectorFilters() => SizedBox(
    height: 54,
    child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemCount: sectors.length,
      itemBuilder: (_, index) {
        final selected = selectedSector == index;
        return GestureDetector(
          onTap: () {
            setState(() => selectedSector = index);
            _loadWithCurrentControls();
          },
          child: Container(
            margin: const EdgeInsets.only(right: 10, top: 10, bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF22C55E)
                  : const Color(0xFF0A0F1C),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              sectors[index],
              style: TextStyle(
                color: selected ? Colors.black : Colors.white70,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _buildCategoryBar() => SizedBox(
    height: 82,
    child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      itemBuilder: (_, index) {
        final item = categories[index];
        final selected = selectedCategory == index;
        return GestureDetector(
          onTap: () {
            setState(() => selectedCategory = index);
            if (index != 2) _loadWithCurrentControls();
          },
          child: SizedBox(
            width: 78,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item.icon,
                  color: selected ? const Color(0xFF22C55E) : Colors.white60,
                  size: 28,
                ),
                const SizedBox(height: 7),
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? const Color(0xFF22C55E) : Colors.white70,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _buildListingGrid(MarketRepository repository, String? currentUserId) {
    final items = repository.items;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index == items.length) {
            return repository.isLoadingMore
                ? const _SkeletonCard()
                : const SizedBox.shrink();
          }
          final listing = items[index];
          return listing.type == ListingType.service
              ? ServiceCard(
                  listing: listing,
                  onTap: () => _openListing(listing),
                  onRespond: () {},
                  isPending: false,
                  isConnected: false,
                  isSending: false,
                  isOwner: currentUserId == listing.owner.id,
                  onRetryVideo: () {
                    Navigator.push<Listing>(
                      context,
                      MaterialPageRoute<Listing>(
                        builder: (_) =>
                            OfferServiceScreen(existingListing: listing),
                      ),
                    ).then((updated) {
                      if (updated != null && mounted) {
                        _onListingPublished(updated);
                      } else {
                        repository.refresh();
                      }
                    });
                  },
                )
              : ProductCard(
                  listing: listing,
                  onTap: () => _openListing(listing),
                );
        }, childCount: items.length + (repository.isLoadingMore ? 1 : 0)),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.67,
        ),
      ),
    );
  }

  void _openListing(Listing listing) {
    Navigator.push(
      context,
      NeuralBizTransitions.fadeSlide(
        listing.type == ListingType.service
            ? ServiceDetailsScreen(listing: listing)
            : ProductDetailsScreen(listing: listing),
        horizontal: true,
      ),
    );
  }
}

class _MarketCategory {
  const _MarketCategory(this.title, this.icon);

  final String title;
  final IconData icon;
}

class _FeaturedHeader extends StatelessWidget {
  const _FeaturedHeader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
    child: Text(
      'Featured Listings',
      style: TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) => const Card(
    color: Color(0xFF0A0F1C),
    child: Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: NeuralBizShimmer()),
          SizedBox(height: 10),
          NeuralBizShimmer(height: 14),
          SizedBox(height: 8),
          NeuralBizShimmer(width: 80, height: 12),
        ],
      ),
    ),
  );
}
