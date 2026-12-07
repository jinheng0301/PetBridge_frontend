import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/gen_widget_strings.dart';

void main() {
  test('generated files match the ARB files', () {
    final files = widgetStringFiles('assets/l10n');
    expect(
      files.keys,
      unorderedEquals([
        'values/widget_strings.xml',
        'values-zh-rCN/widget_strings.xml',
        'values-zh-rTW/widget_strings.xml',
        'values-ja/widget_strings.xml',
        'values-ko/widget_strings.xml',
      ]),
    );
    for (final MapEntry(:key, :value) in files.entries) {
      final onDisk = File('android/app/src/main/res/$key').readAsStringSync();
      expect(
        onDisk,
        value,
        reason: '$key is stale: run dart run tool/gen_widget_strings.dart',
      );
    }
    expect(files['values-zh-rCN/widget_strings.xml'], contains('看看小屋里谁在'));
    expect(files['values-zh-rTW/widget_strings.xml'], contains('看看小屋裡誰在'));
  });

  test('escapes xml', () {
    final xml = widgetStringsXml({
      'widget_label': "Tom & Jerry's <cabin>",
      'widget_picker_desc': 'a "b"',
    });
    expect(xml, contains(r"Tom &amp; Jerry\'s &lt;cabin&gt;"));
    expect(xml, contains(r'a \"b\"'));
  });
}
