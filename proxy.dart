import 'dart:io';
import 'dart:convert';

void main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 3000);
  print('Прокси на http://localhost:3000');
  print('Нажмите Ctrl+C для остановки');

  await for (HttpRequest request in server) {
    request.response.headers.add('Access-Control-Allow-Origin', '*');
    request.response.headers.add('Content-Type', 'application/json; charset=utf-8');

    if (request.method == 'OPTIONS') {
      request.response.statusCode = 200;
      await request.response.close();
      continue;
    }

    try {
      final path = request.uri.path;
      String apiUrl;

      if (path.startsWith('/search/')) {
        final term = path.substring(8);
        final type = request.uri.queryParameters['type'] ?? 'person';
        apiUrl = 'https://ruz.fa.ru/api/search?type=$type&term=$term';
        print('Поиск: $term');
      } else if (path.startsWith('/schedule/')) {
        apiUrl = 'https://ruz.fa.ru$path';
        if (request.uri.query.isNotEmpty) {
          apiUrl += '?${request.uri.query}';
        }
        print('Расписание: $apiUrl');
      } else {
        request.response.statusCode = 404;
        await request.response.close();
        continue;
      }

      final client = HttpClient();
      final req = await client.getUrl(Uri.parse(apiUrl));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      request.response.write(body);
      request.response.statusCode = res.statusCode;
      client.close();
    } catch (e) {
      print('Ошибка: $e');
      request.response.statusCode = 500;
      request.response.write('{"error": "$e"}');
    }

    await request.response.close();
  }
}
