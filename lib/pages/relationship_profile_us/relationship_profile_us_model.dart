import '/components/bottom_nav6/bottom_nav6_widget.dart';
import '/components/button/button_widget.dart';
import '/components/goal_progress/goal_progress_widget.dart';
import '/components/info_tile/info_tile_widget.dart';
import '/components/profile_header/profile_header_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'relationship_profile_us_widget.dart' show RelationshipProfileUsWidget;
import 'package:flutter/material.dart';

class RelationshipProfileUsModel extends FlutterFlowModel<RelationshipProfileUsWidget> {
  late ProfileHeaderModel profileHeaderModel;
  late InfoTileModel infoTileModel1;
  late InfoTileModel infoTileModel2;
  late InfoTileModel infoTileModel3;
  late InfoTileModel infoTileModel4;
  late InfoTileModel infoTileModel5;
  late InfoTileModel infoTileModel6;
  late InfoTileModel infoTileModel7;
  late GoalProgressModel goalProgressModel1;
  late GoalProgressModel goalProgressModel2;
  late ButtonModel buttonModel;
  late BottomNav6Model bottomNavModel;

  @override
  void initState(BuildContext context) {
    profileHeaderModel = createModel(context, () => ProfileHeaderModel());
    infoTileModel1 = createModel(context, () => InfoTileModel());
    infoTileModel2 = createModel(context, () => InfoTileModel());
    infoTileModel3 = createModel(context, () => InfoTileModel());
    infoTileModel4 = createModel(context, () => InfoTileModel());
    infoTileModel5 = createModel(context, () => InfoTileModel());
    infoTileModel6 = createModel(context, () => InfoTileModel());
    infoTileModel7 = createModel(context, () => InfoTileModel());
    goalProgressModel1 = createModel(context, () => GoalProgressModel());
    goalProgressModel2 = createModel(context, () => GoalProgressModel());
    buttonModel = createModel(context, () => ButtonModel());
    bottomNavModel = createModel(context, () => BottomNav6Model());
  }

  @override
  void dispose() {
    profileHeaderModel.dispose();
    infoTileModel1.dispose();
    infoTileModel2.dispose();
    infoTileModel3.dispose();
    infoTileModel4.dispose();
    infoTileModel5.dispose();
    infoTileModel6.dispose();
    infoTileModel7.dispose();
    goalProgressModel1.dispose();
    goalProgressModel2.dispose();
    buttonModel.dispose();
    bottomNavModel.dispose();
  }
}
