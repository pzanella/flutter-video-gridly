import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:video_gridly/services/fetch.dart';
import 'package:video_gridly/widgets/player.dart';

class DetailPage extends StatefulWidget {
  final String title;
  final num itemId;
  const DetailPage({super.key, required this.title, required this.itemId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<PlayerWidget?> futureItem;
  final ApiService apiService = ApiService(
    baseUrl: dotenv.env['API_BASE_URL'] ?? '',
  );

  @override
  void initState() {
    super.initState();
    futureItem = apiService.fetchItem(widget.itemId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        titleSpacing: 0,
        centerTitle: false,
        title: Text(
          widget.title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<PlayerWidget?>(
        future: futureItem,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          } else if (!snapshot.hasData ||
              snapshot.data == null ||
              snapshot.data!.videoUrl.isEmpty) {
            return const Center(child: Text('No video found'));
          }
          final item = snapshot.data!;
          return PlayerWidget(videoUrl: item.videoUrl);
        },
      ),
    );
  }
}
