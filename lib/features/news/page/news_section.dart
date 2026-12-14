import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_colors.dart';
import 'package:ameenx/features/news/cubit/news_cubit/news_cubit.dart';
import 'package:ameenx/widget/skeleton/news_skeleton.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/features/news/news_demo_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class NewsSection extends StatelessWidget {
  const NewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsListCubit, NewsListState>(
      builder: (context, state) {
        return switch (state) {
          NewsListLoading() || NewsListInitial() => const NewsSkeleton(),
          NewsListFailure(:final message) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(message, style: TextStyle(color: Colors.grey[600])),
          ),
          NewsListLoaded(:final items) when items.isEmpty =>
            const SizedBox.shrink(),
          NewsListLoaded(:final items) => _NewsCarousel(items: items),
        };
      },
    );
  }
}

class _NewsCarousel extends StatefulWidget {
  final List<dynamic> items; // NewsListItem
  const _NewsCarousel({required this.items});

  @override
  State<_NewsCarousel> createState() => _NewsCarouselState();
}

class _NewsCarouselState extends State<_NewsCarousel> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final news = widget.items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _NewsCard(news: news),
              );
            },
          ),
        ),
        // จุดบอกหน้าปัจจุบัน — ไม่โชว์เลยถ้ามีข่าวใบเดียว (ไม่มีอะไรให้เลื่อน)
        if (widget.items.length > 1) ...[
          const SizedBox(height: 12),
          Center(
            child: SmoothPageIndicator(
              controller: _controller,
              count: widget.items.length,
              effect: ExpandingDotsEffect(
                dotHeight: 5,
                dotWidth: 5,
                spacing: 5,
                expansionFactor: 4,
                activeDotColor: AppColors.primary,
                dotColor: const Color(0xFFD9D9D9),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  final dynamic news; // NewsListItem
  const _NewsCard({required this.news});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.newsDetail(news.id)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey[200],
          border: Border.all(color: AppColors.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: kUseDemoNewsImage
                  ? Image.asset(
                      kDemoNewsImage,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : news.coverImageUrl != null
                  ? Image.network(
                      news.coverImageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Image.asset('assets/image/new1.png'),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: LoadingView());
                      },
                    )
                  : const Icon(Icons.newspaper_outlined, size: 48),
            ),
          ],
        ),
      ),
    );
  }
}
