import '/flutter_flow/flutter_flow_util.dart';
import 'app_passcode_widget.dart' show AppPasscodeWidget;
import 'package:flutter/material.dart';

class AppPasscodeModel extends FlutterFlowModel<AppPasscodeWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for PIN input.
  TextEditingController? pinController;
  String? Function(BuildContext, String?)? pinControllerValidator;

  @override
  void initState(BuildContext context) {
    pinController = TextEditingController();
  }

  @override
  void dispose() {
    pinController?.dispose();
  }
}
