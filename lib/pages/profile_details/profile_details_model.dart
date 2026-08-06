import '/flutter_flow/flutter_flow_util.dart';
import 'profile_details_widget.dart' show ProfileDetailsWidget;
import 'package:flutter/material.dart';

class ProfileDetailsModel extends FlutterFlowModel<ProfileDetailsWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for name input.
  TextEditingController? nameController;
  String? Function(BuildContext, String?)? nameControllerValidator;
  
  // State field(s) for email input (read-only usually, but for display).
  TextEditingController? emailController;
  String? Function(BuildContext, String?)? emailControllerValidator;

  // State field(s) for phone input.
  TextEditingController? phoneController;
  String? Function(BuildContext, String?)? phoneControllerValidator;

  // State field(s) for current password input.
  TextEditingController? currentPasswordController;
  String? Function(BuildContext, String?)? currentPasswordControllerValidator;

  // State field(s) for new password input.
  TextEditingController? newPasswordController;
  String? Function(BuildContext, String?)? newPasswordControllerValidator;

  // State field(s) for confirm new password input.
  TextEditingController? confirmPasswordController;
  String? Function(BuildContext, String?)? confirmPasswordControllerValidator;

  bool passwordVisibility1 = false;
  bool passwordVisibility2 = false;
  bool passwordVisibility3 = false;

  @override
  void initState(BuildContext context) {
    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    nameController?.dispose();
    emailController?.dispose();
    phoneController?.dispose();
    currentPasswordController?.dispose();
    newPasswordController?.dispose();
    confirmPasswordController?.dispose();
  }
}
