import 'package:ameenx/features/news/cubit/news_detail_cubit/news_detail_cubit.dart';
import 'package:ameenx/widget/splash_loading_view.dart';
import 'package:ameenx/features/news/news_demo_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../../../../core/di/injection.dart';

class NewsDetailPage extends StatelessWidget {
  final String newsId;
  const NewsDetailPage({super.key, required this.newsId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NewsDetailCubit>()..load(newsId),
      child: Scaffold(
        appBar: AppBar(title: const Text('รายละเอียดข่าว')),
        body: BlocBuilder<NewsDetailCubit, NewsDetailState>(
          builder: (context, state) {
            return switch (state) {
              NewsDetailLoading() => const Center(child: LoadingView()),
              NewsDetailFailure(:final message) => Center(child: Text(message)),
              NewsDetailLoaded(:final detail) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (kUseDemoNewsImage)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        kDemoNewsImage,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  else if (detail.imageUrls.isNotEmpty)
                    SizedBox(
                      height: 120,
                      child: PageView(
                        children: detail.imageUrls
                            .map(
                              (url) => ClipRRect(
                                borderRadius: BorderRadius.circular(12),

                                child: Image.network(
                                  url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Image.asset(
                                    'assets/image/new1.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  const SizedBox(height: 16),

                  HtmlWidget(detail.description),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}
