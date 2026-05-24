import 'dart:io';
import 'dart:convert';

// Простая транслитерация кириллицы в латиницу
String transliterate(String text) {
  const cyrillic = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя';
  const latin = 'abvgdeejzijklmnoprstufhcčššʺyʹèûâ';
  
  // Пока просто возвращаем оригинал, но можно добавить транслит при необходимости
  return text;
}

void main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 3000);
  print('✅ Прокси на http://localhost:3000');
  print('📡 Перенаправляет запросы на https://ruz.fa.ru');
  print('🛑 Нажмите Ctrl+C для остановки\n');

  await for (HttpRequest request in server) {
    request.response.headers.add('Access-Control-Allow-Origin', '*');
    request.response.headers.add('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    request.response.headers.add('Access-Control-Allow-Headers', '*');
    request.response.headers.add('Content-Type', 'application/json; charset=utf-8');

    if (request.method == 'OPTIONS') {
      request.response.statusCode = 200;
      await request.response.close();
      continue;
    }

    try {
      final path = request.uri.path;
      final query = request.uri.query;
      
      String apiUrl;
      
      if (path == '/search') {
        // Проксируем как есть
        apiUrl = 'https://ruz.fa.ru/api/search?$query';
        print('[🔍 ПОИСК] $apiUrl');
      } 
      else if (path.startsWith('/api/schedule/')) {
        apiUrl = 'https://ruz.fa.ru$path';
        if (query.isNotEmpty) {
          apiUrl += '?$query';
        }
        print('[📅 РАСПИСАНИЕ] $apiUrl');
      }
      else {
        print('[❌ ОШИБКА] Неизвестный маршрут: $path');
        request.response.statusCode = 404;
        request.response.write('{"error": "Маршрут не найден"}');
        await request.response.close();
        continue;
      }

      final client = HttpClient();
      final req = await client.getUrl(Uri.parse(apiUrl));
      req.headers.add('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36');
      final res = await req.close();
      
      final body = await res.transform(utf8.decoder).join();
      
      request.response.statusCode = res.statusCode;
      request.response.write(body);
      client.close();
      
      print('  ✅ Статус: ${res.statusCode}');
      if (res.statusCode == 200) {
        print('  📦 Размер ответа: ${body.length} байт');
      }
      
    } catch (e) {
      print('[❌ ОШИБКА] $e');
      request.response.statusCode = 500;
      request.response.write('{"error": "$e"}');
    }
    
    await request.response.close();
  }
}