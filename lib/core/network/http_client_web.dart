import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

/// Browsers send the session cookie to another origin only with credentials.
http.Client buatClient() => BrowserClient()..withCredentials = true;
