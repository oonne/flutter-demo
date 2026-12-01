import 'package:material_ui/material_ui.dart';

import 'tabs_model.dart';

class TabsViewModel extends ChangeNotifier {
  final TabsModel model = TabsModel();

  void init(Map<String, dynamic>? extra) {
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    model.selectedIndex = index;
    notifyListeners();
  }

  void setSegmentSelectedIndex(int index) {
    model.segmentSelectedIndex = index;
    notifyListeners();
  }
}