import 'package:flutter/foundation.dart';

import '../profile/models/user_model.dart';

class BehaviorProvider extends ChangeNotifier {
  double _sleepHours = 7.0;
  double _screenTimeHours = 4.0;
  int _socialLevel = 4;
  bool _initializedFromUser = false;

  double get sleepHours => _sleepHours;
  double get screenTimeHours => _screenTimeHours;
  int get socialLevel => _socialLevel;

  void syncFromUser(UserModel? user) {
    if (_initializedFromUser || user == null) {
      return;
    }

    _sleepHours = user.sleepHoursDefault;
    _initializedFromUser = true;
    notifyListeners();
  }

  void resetForNewEntry(UserModel? user) {
    _sleepHours = user?.sleepHoursDefault ?? _sleepHours;
    _screenTimeHours = 4.0;
    _socialLevel = 4;
    notifyListeners();
  }

  void updateSleep(double value) {
    _sleepHours = value;
    notifyListeners();
  }

  void updateScreenTime(double value) {
    _screenTimeHours = value;
    notifyListeners();
  }

  void updateSocial(int value) {
    _socialLevel = value;
    notifyListeners();
  }
}
