import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:video_gridly/models/item.dart';
import 'package:video_gridly/widgets/player.dart';

class ApiService {
  final String baseUrl;

  ApiService({required this.baseUrl});

  Future<List<Item>> fetchItems() async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/assets',
      ),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final items = data.map<Item>((json) {
        final assetId = json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0;
        final title = json['title']?.toString() ?? 'No title';
        final imageUrl = "${json['imageUrl']}?random=${Random().nextInt(1000000)}".toString();
        return Item(assetId: assetId, title: title, imageUrl: imageUrl);
      }).toList();
      return items;
    } else {
      throw Exception('Failed to load items');
    }
  }

  Future<PlayerWidget?> fetchItem(num id) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/assets/$id',
      ),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final videoUrl = data['videoUrl'];
      return PlayerWidget(videoUrl: videoUrl);
    } else {
      throw Exception('Failed to load item');
    }
  }
}
