import 'package:flutter/foundation.dart';

import '../../core/database/database_helper.dart';
import 'models/user_model.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider() {
    loadUser();
  }

  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await DatabaseHelper.instance.getUser();
    } catch (_) {
      _currentUser = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateUser(UserModel user) async {
    _isLoading = true;
    notifyListeners();

    try {
      await DatabaseHelper.instance.upsertUser(user);
      _currentUser = await DatabaseHelper.instance.getUser();
    } catch (_) {
      // Keep previous state when update fails.
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> resetAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await DatabaseHelper.instance.clearAllData();
      _currentUser = null;
    } catch (_) {
      // Ignore and keep state.
    }

    _isLoading = false;
    notifyListeners();
  }
}
