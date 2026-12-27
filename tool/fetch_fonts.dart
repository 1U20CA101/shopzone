// One-off helper: downloads the bundled Inter font files and their licence.
//
// Usage: dart run tool/fetch_fonts.dart
//
// The files are committed under assets/google_fonts so the app never needs to
// fetch fonts at runtime.
import 'dart:async';
import 'dart:io';

const String _gstatic =
    'https://fonts.gstatic.com/s/inter/v21/'
    'UcCO3FwrK3iLTeHuS_nVMrMxCp50SjIw2boKoduKmMEVu';

const Map<String, String> _files = <String, String>{
  'Inter-Regular.ttf': '${_gstatic}LyfAZ9hjQ.ttf',
  'Inter-Medium.ttf': '${_gstatic}I6fAZ9hjQ.ttf',
  'Inter-SemiBold.ttf': '${_gstatic}GKYAZ9hjQ.ttf',
  'Inter-Bold.ttf': '${_gstatic}FuYAZ9hjQ.ttf',
  'Inter-ExtraBold.ttf': '${_gstatic}DyYAZ9hjQ.ttf',
  'OFL-Inter.txt':
      'https://raw.githubusercontent.com/google/fonts/main/ofl/inter/OFL.txt',
};

Future<void> main() async {
  final Directory outDir = Directory('assets/google_fonts');
  await outDir.create(recursive: true);

  final HttpClient client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);
  int failures = 0;

  for (final MapEntry<String, String> entry in _files.entries) {
    final File target = File('${outDir.path}/${entry.key}');
    if (await target.exists() && await target.length() > 1024) {
      stdout.writeln('skip ${entry.key} (already present)');
      continue;
    }
    final Stopwatch watch = Stopwatch()..start();
    try {
      final HttpClientRequest request = await client
          .getUrl(Uri.parse(entry.value))
          .timeout(const Duration(seconds: 15));
      request.followRedirects = true;
      final HttpClientResponse response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode != HttpStatus.ok) {
        stdout.writeln(
          'FAIL ${entry.key}: HTTP ${response.statusCode} '
          '(${watch.elapsedMilliseconds}ms)',
        );
        failures++;
        continue;
      }
      final List<int> bytes = <int>[];
      await for (final List<int> chunk in response.timeout(
        const Duration(seconds: 20),
      )) {
        bytes.addAll(chunk);
      }
      await target.writeAsBytes(bytes, flush: true);
      stdout.writeln(
        'ok   ${entry.key}: ${bytes.length} bytes '
        '(${watch.elapsedMilliseconds}ms)',
      );
    } on Object catch (error) {
      failures++;
      stdout.writeln(
        'FAIL ${entry.key} after ${watch.elapsedMilliseconds}ms: $error',
      );
    }
  }

  client.close(force: true);
  stdout.writeln(failures == 0 ? 'All font files ready.' : '$failures failed.');
  exitCode = failures == 0 ? 0 : 1;
}
