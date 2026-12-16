import 'dart:io';
import 'dart:convert';

void main() {
  final now = DateTime.now();
  final data = {
    'buildDate':
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    'buildTime':
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}',
  };

  final file = File('assets/build_info.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(json.encode(data));
  final rezult =
      'Build info generated: ${data['buildDate']} ${data['buildTime']}';
  //final rezult = 'Build info generated: ${data['buildTime']}';
  print(rezult);
}
