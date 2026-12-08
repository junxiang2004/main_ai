import 'package:flutter/foundation.dart';

import 'models.dart';

// Local preview only; no account or cloud data is created.
class AppStore extends ChangeNotifier {
  bool isSignedIn = false;
  final business = const BusinessProfile(
    id: 'preview',
    name: 'HOLLYBIZ Preview',
    currencyCode: 'MYR',
    timeZone: 'Asia/Kuala_Lumpur',
  );

  Future<void> signIn() async {
    isSignedIn = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    isSignedIn = false;
    notifyListeners();
  }
}
