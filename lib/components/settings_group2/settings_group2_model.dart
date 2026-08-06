import '/components/settings_tile/settings_tile_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'settings_group2_widget.dart' show SettingsGroup2Widget;
import 'package:flutter/material.dart';

class SettingsGroup2Model extends FlutterFlowModel<SettingsGroup2Widget> {
  ///  State fields for stateful widgets in this component.

  // Model for SettingsTile.
  late SettingsTileModel settingsTileModel1;

  @override
  void initState(BuildContext context) {
    settingsTileModel1 = createModel(context, () => SettingsTileModel());
  }

  @override
  void dispose() {
    settingsTileModel1.dispose();
  }
}
