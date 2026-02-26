import 'package:flutter_test/flutter_test.dart';
import 'package:ldav_app/main.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  testWidgets('LDAV Full-Screen WebView smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LDAVApp());

    // Verify that the LDAVWebViewPage is present.
    expect(find.byType(LDAVWebViewPage), findsOneWidget);
    
    // Verify that the WebViewWidget is present.
    expect(find.byType(WebViewWidget), findsOneWidget);
  });
}
