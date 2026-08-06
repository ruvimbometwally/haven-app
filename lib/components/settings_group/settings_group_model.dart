import '/components/button/button_widget.dart';
import '/components/settings_tile/settings_tile_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'settings_group_widget.dart' show SettingsGroupWidget;
import 'package:flutter/material.dart';

class SettingsGroupModel extends FlutterFlowModel<SettingsGroupWidget> {
  ///  State fields for stateful widgets in this component.

  // Model for SettingsTile.
  late SettingsTileModel settingsTileModel1;
  // Model for Button.
  late ButtonModel disconnectButtonModel;

  @override
  void initState(BuildContext context) {
    settingsTileModel1 = createModel(context, () => SettingsTileModel());
    disconnectButtonModel = createModel(context, () => ButtonModel());
  }

  @override
  void dispose() {
    settingsTileModel1.dispose();
    disconnectButtonModel.dispose();
  }
}
