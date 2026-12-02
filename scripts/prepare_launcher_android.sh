#!/usr/bin/env bash
set -euo pipefail

# Only the generated Android host is edited. The launcher has no native services.
python3 - <<'PY'
from pathlib import Path
import re
import xml.etree.ElementTree as ET

manifest = Path('android/app/src/main/AndroidManifest.xml')
gradle = Path('android/app/build.gradle.kts')
activity = Path('android/app/src/main/kotlin/com/axon/axon_flclash_flutter/MainActivity.kt')
if not all(path.is_file() for path in (manifest, gradle, activity)):
    raise SystemExit('Generate the Kotlin Android host with flutter create first.')

source = gradle.read_text(encoding='utf-8')
matches = re.findall(r'applicationId\s*=\s*"([^"]+)"', source)
if len(matches) != 1 or matches[0] not in {
    'com.axon.axon_flclash_flutter', 'com.axon.matrixlauncher.preview'
}:
    raise SystemExit('Unexpected Android applicationId; refusing to edit another host.')
if 'namespace = "com.axon.axon_flclash_flutter"' not in source:
    raise SystemExit('Unexpected Android namespace; keep the generated Kotlin package.')

android = 'http://schemas.android.com/apk/res/android'
ET.register_namespace('android', android)
tree = ET.parse(manifest)
app = tree.getroot().find('application')
if app is None:
    raise SystemExit('Generated Android application element is missing.')
app.set(f'{{{android}}}label', 'Matrix UI 预览')

source = re.sub(r'(applicationId\s*=\s*")[^"]+(\")',
                r'\g<1>com.axon.matrixlauncher.preview\2', source, count=1)
gradle.write_text(source, encoding='utf-8')
ET.indent(tree, space='    ')
tree.write(manifest, encoding='utf-8', xml_declaration=True)

# A reused generated host may previously have contained the gallery's bridge.
activity.write_text(
    'package com.axon.axon_flclash_flutter\n\n'
    'import io.flutter.embedding.android.FlutterActivity\n\n'
    'class MainActivity : FlutterActivity()\n', encoding='utf-8')

template_test = Path('test/widget_test.dart')
if template_test.is_file() and 'MyApp' in template_test.read_text(encoding='utf-8'):
    template_test.unlink()

print('Prepared Matrix UI 预览 / com.axon.matrixlauncher.preview (pure FlutterActivity).')
PY
