import '/components/bottom_nav7/bottom_nav7_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'shared_calendar_widget.dart' show SharedCalendarWidget;
import 'package:flutter/material.dart';

class SharedCalendarModel extends FlutterFlowModel<SharedCalendarWidget> {
  ///  Local state fields for this page.
  DateTime? selectedDate;
  DateTime? currentMonth;

  ///  State fields for stateful widgets in this page.
  // Model for BottomNav.
  late BottomNav7Model bottomNavModel;

  @override
  void initState(BuildContext context) {
    selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    bottomNavModel = createModel(context, () => BottomNav7Model());
  }

  @override
  void dispose() {
    bottomNavModel.dispose();
  }
}
