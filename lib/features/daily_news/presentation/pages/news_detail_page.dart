import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:news_app_clean_architecture_bloc/core/global_widgets/custom_back_button.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';
import 'package:url_launcher/url_launcher.dart';

class NewsDetailsPage extends StatelessWidget {
  final ArticleEntity article;

  const NewsDetailsPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitle(),
                  const SizedBox(height: 12),
                  _buildMeta(),
                  const SizedBox(height: 16),
                  _buildDescription(),
                  const SizedBox(height: 20),
                  _buildOpenButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      automaticallyImplyActions: false,
      leading: CustomBackButton(),
      flexibleSpace: FlexibleSpaceBar(
        background: article.urlToImage != null
            ? CachedNetworkImage(
                imageUrl: article.urlToImage!,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey,
                  child: const Icon(Icons.image, size: 80),
                ),
              )
            : Container(
                color: Colors.grey,
                child: const Icon(Icons.image, size: 80),
              ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      article.title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildMeta() {
    final date = article.publishedAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(article.publishedAt!)
        : "Unknown date";

    return Row(
      children: [
        Expanded(
          child: Text(
            article.source.name,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        Text(date, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildDescription() {
    return Text(
      article.description ?? "No description available.",
      style: const TextStyle(fontSize: 16, height: 1.5),
    );
  }

  Widget _buildOpenButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final url = Uri.parse(article.url);
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        },
        child: const Text("Read Full Article"),
      ),
    );
  }
}
