import '/components/bottom_nav2/bottom_nav2_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'conversations_widget.dart' show ConversationsWidget;
import 'package:flutter/material.dart';

class ConversationsModel extends FlutterFlowModel<ConversationsWidget> {
  ///  State fields for stateful widgets in this page.

  // Model for BottomNav.
  late BottomNav2Model bottomNavModel;
  
  // State field(s) for message input.
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;

  // Search state
  bool isSearchActive = false;
  TextEditingController? searchController;
  
  // Pinned state
  bool showPinnedOnly = false;

  @override
  void initState(BuildContext context) {
    bottomNavModel = createModel(context, () => BottomNav2Model());
    textController = TextEditingController();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    bottomNavModel.dispose();
    textController?.dispose();
    searchController?.dispose();
  }
}
