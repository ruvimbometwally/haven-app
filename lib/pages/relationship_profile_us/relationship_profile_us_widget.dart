import '../../auth/firebase_auth/auth_util.dart';
import '../../backend/backend.dart';
import '/components/bottom_nav6/bottom_nav6_widget.dart';
import '/components/button/button_widget.dart';
import '/components/goal_progress/goal_progress_widget.dart';
import '/components/info_tile/info_tile_widget.dart';
import '/components/profile_header/profile_header_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'relationship_profile_us_model.dart';
export 'relationship_profile_us_model.dart';

class RelationshipProfileUsWidget extends StatefulWidget {
  const RelationshipProfileUsWidget({super.key});

  static String routeName = 'RelationshipProfileUs';
  static String routePath = '/relationshipProfileUs';

  @override
  State<RelationshipProfileUsWidget> createState() =>
      _RelationshipProfileUsWidgetState();
}

class _RelationshipProfileUsWidgetState
    extends State<RelationshipProfileUsWidget> {
  late RelationshipProfileUsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _updateCouplePhoto(DocumentReference? coupleRef) async {
    if (coupleRef == null) return;

    final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Gallery'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ));

    if (source == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading photo...')),
      );
    }

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          'couples/${coupleRef.id}/profile/${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(pickedFile.path));
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await coupleRef.update({
        'photo_url': downloadUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading photo: $e')),
        );
      }
    }
  }

  Future<void> _updatePartnerNickname() async {
    final nicknameController = TextEditingController(text: currentUserDocument!.partnerNickname);
    final nickname = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24.0,
          right: 24.0,
          top: 24.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Partner Nickname',
              style: FlutterFlowTheme.of(context).headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Set a special nickname for your partner.',
              style: FlutterFlowTheme.of(context).labelMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: nicknameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Enter nickname...',
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: FlutterFlowTheme.of(context).alternate,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: FlutterFlowTheme.of(context).primary,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              style: FlutterFlowTheme.of(context).bodyLarge,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    child: wrapWithModel(
                      model: _model.buttonModel,
                      updateCallback: () => safeSetState(() {}),
                      child: const ButtonWidget(
                        content: 'Cancel',
                        variant: 'outline',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pop(context, nicknameController.text),
                    child: wrapWithModel(
                      model: _model.buttonModel,
                      updateCallback: () => safeSetState(() {}),
                      child: const ButtonWidget(
                        content: 'Save',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );

    if (nickname != null) {
      await currentUserReference!.update({
        'partner_nickname': nickname,
      });
    }
  }

  Future<void> _updatePartnerPreferredPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Gallery'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Camera'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ));

    if (source == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading photo...')),
      );
    }

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          'users/$currentUserUid/partner_photo/${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(pickedFile.path));
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await currentUserReference!.update({
        'partner_photo_url': downloadUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Partner photo updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading photo: $e')),
        );
      }
    }
  }

  Future<void> _showLoveLanguagesPicker() async {
    final allLanguages = [
      'Words of Affirmation',
      'Acts of Service',
      'Receiving Gifts',
      'Quality Time',
      'Physical Touch',
    ];

    final currentSelected = List<String>.from(currentUserDocument!.loveLanguages);

    final selected = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Your Love Languages',
                    style: FlutterFlowTheme.of(context).headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select your primary love languages.',
                    style: FlutterFlowTheme.of(context).labelMedium,
                  ),
                  const SizedBox(height: 16),
                  ...allLanguages.map((lang) => CheckboxListTile(
                        title: Text(lang,
                            style: FlutterFlowTheme.of(context).bodyLarge),
                        value: currentSelected.contains(lang),
                        onChanged: (val) {
                          setModalState(() {
                            if (val == true) {
                              currentSelected.add(lang);
                            } else {
                              currentSelected.remove(lang);
                            }
                          });
                        },
                        activeColor: FlutterFlowTheme.of(context).primary,
                        controlAffinity: ListTileControlAffinity.trailing,
                      )),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          child: wrapWithModel(
                            model: _model.buttonModel,
                            updateCallback: () => safeSetState(() {}),
                            child: const ButtonWidget(
                              content: 'Cancel',
                              variant: 'outline',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.pop(context, currentSelected),
                          child: wrapWithModel(
                            model: _model.buttonModel,
                            updateCallback: () => safeSetState(() {}),
                            child: const ButtonWidget(
                              content: 'Save',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (selected != null) {
      await currentUserReference!.update({
        'loveLanguages': selected,
      });
    }
  }

  Future<void> _showMilestonePicker(CouplesRecord? coupleData) async {
    if (coupleData == null) return;

    final milestones = [
      'Connected',
      'Dating',
      'Exclusive',
      'Living Together',
      'Engaged',
      'Married',
      'Civil Union',
      'Life Partners',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Relationship Milestone',
                  style: FlutterFlowTheme.of(context).headlineSmall,
                ),
              ),
              ...milestones.map((m) => ListTile(
                    title: Text(m, style: FlutterFlowTheme.of(context).bodyLarge),
                    trailing: coupleData.relationshipDuration == m
                        ? Icon(Icons.check_circle,
                            color: FlutterFlowTheme.of(context).primary)
                        : null,
                    onTap: () => Navigator.pop(context, m),
                  )),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

    if (selected != null) {
      await coupleData.reference.update({
        'relationship_duration': selected,
      });
    }
  }

  Future<void> _showStartDatePicker(CouplesRecord? coupleData) async {
    if (coupleData == null) return;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: coupleData.relationshipStartDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: FlutterFlowTheme.of(context).primary,
              onPrimary: Colors.white,
              onSurface: FlutterFlowTheme.of(context).primaryText,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: FlutterFlowTheme.of(context).primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      await coupleData.reference.update({
        'relationship_start_date': pickedDate,
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RelationshipProfileUsModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        drawer: const SideNavWidget(
          selectedPage: 'RelationshipProfileUs',
        ),
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNav6Widget(),
        ),
        body: SafeArea(
          top: true,
          child: AuthUserStreamWidget(
            builder: (context) {
              if (currentUserDocument == null) {
                return const Center(child: CircularProgressIndicator());
              }

              final coupleRef = currentUserDocument!.coupleRef;
              final partnerId = currentUserDocument!.partnerId;

              return StreamBuilder<CouplesRecord>(
                stream: coupleRef != null
                    ? CouplesRecord.getDocument(coupleRef)
                    : const Stream.empty(),
                builder: (context, coupleSnapshot) {
                  final coupleData = coupleSnapshot.data;

                  return StreamBuilder<UsersRecord>(
                    stream: partnerId.isNotEmpty
                        ? UsersRecord.getDocument(
                            UsersRecord.collection.doc(partnerId))
                        : const Stream.empty(),
                    builder: (context, partnerSnapshot) {
                      final partnerData = partnerSnapshot.data;
                      final partnerName = partnerData?.displayName ?? 'Partner';
                      final relationshipDuration = functions
                          .relationshipDurationLabel(
                              coupleData?.relationshipStartDate);

                      return Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                24.0, 24.0, 24.0, 16.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    FlutterFlowIconButton(
                                      borderRadius: 8.0,
                                      buttonSize: 40.0,
                                      fillColor: Colors.transparent,
                                      icon: Icon(
                                        Icons.menu_rounded,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        size: 24.0,
                                      ),
                                      onPressed: () async {
                                        scaffoldKey.currentState!.openDrawer();
                                      },
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'Our Profile',
                                      style: FlutterFlowTheme.of(context)
                                          .headlineSmall,
                                    ),
                                  ],
                                ),
                                FlutterFlowIconButton(
                                  borderRadius: 8.0,
                                  buttonSize: 40.0,
                                  fillColor: Colors.transparent,
                                  icon: Icon(
                                    Icons.settings_rounded,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    size: 24.0,
                                  ),
                                  onPressed: () async {
                                    context.goNamed(
                                        SettingsPrivacyWidget.routeName);
                                  },
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              primary: false,
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: StreamBuilder<List<ListItemsRecord>>(
                                  stream: coupleRef != null
                                      ? queryListItemsRecord(
                                          queryBuilder: (q) => q.where(
                                              'couple_ref',
                                              isEqualTo: coupleRef),
                                        )
                                      : Stream.value([]),
                                  builder: (context, snapshot) {
                                    final allListItems = snapshot.data ?? [];
                                    final remainingItems = allListItems
                                        .where((e) => !e.isChecked)
                                        .length;

                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            await _updateCouplePhoto(coupleRef);
                                          },
                                          child: wrapWithModel(
                                            model: _model.profileHeaderModel,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ProfileHeaderWidget(
                                              imageDesc: coupleData?.photoUrl !=
                                                          null &&
                                                      coupleData!.photoUrl
                                                          .isNotEmpty
                                                  ? coupleData.photoUrl
                                                  : 'https://firebasestorage.googleapis.com/v0/b/haven-ut6jze.firebasestorage.app/o/dashboard_placeholder.png?alt=media&token=49e0d9e2-f37f-4375-9d13-cd85293233c7',
                                              names:
                                                  '${currentUserDisplayName.split(' ').first} & ${partnerName.split(' ').first}',
                                              duration: relationshipDuration,
                                            ),
                                          ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsetsDirectional
                                                      .fromSTEB(
                                                      0.0, 0.0, 0.0, 4.0),
                                              child: Text(
                                                'Partner Preferences',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .titleSmall
                                                    .override(
                                                      font: GoogleFonts
                                                          .plusJakartaSans(
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontStyle,
                                                      ),
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontStyle,
                                                      lineHeight: 1.4,
                                                    ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                await _updatePartnerNickname();
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel6,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: const Color(0x00000000),
                                                  icon: Icon(
                                                    Icons.edit_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label: "Partner's Nickname",
                                                  value: currentUserDocument!
                                                          .partnerNickname
                                                          .isNotEmpty
                                                      ? currentUserDocument!
                                                          .partnerNickname
                                                      : 'Tap to set',
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                await _updatePartnerPreferredPhoto();
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel7,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: const Color(0x00000000),
                                                  icon: Icon(
                                                    Icons.camera_alt_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label: "Partner's Photo",
                                                  value: currentUserDocument!
                                                          .partnerPhotoUrl
                                                          .isNotEmpty
                                                      ? 'Photo set'
                                                      : 'Tap to set',
                                                ),
                                              ),
                                            ),
                                          ].divide(const SizedBox(height: 16.0)),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsetsDirectional
                                                      .fromSTEB(
                                                      0.0, 0.0, 0.0, 4.0),
                                              child: Text(
                                                'The Essentials',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .titleSmall
                                                    .override(
                                                      font: GoogleFonts
                                                          .plusJakartaSans(
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleSmall
                                                                .fontStyle,
                                                      ),
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .titleSmall
                                                              .fontStyle,
                                                      lineHeight: 1.4,
                                                    ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                await _showLoveLanguagesPicker();
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel1,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: const Color(0x00000000),
                                                  icon: Icon(
                                                    Icons.favorite_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label: 'Your Love Languages',
                                                  value: currentUserDocument!
                                                          .loveLanguages
                                                          .isNotEmpty
                                                      ? currentUserDocument!
                                                          .loveLanguages
                                                          .join(' & ')
                                                      : 'Tap to set',
                                                ),
                                              ),
                                            ),
                                            wrapWithModel(
                                              model: _model.infoTileModel2,
                                              updateCallback: () =>
                                                  safeSetState(() {}),
                                              child: InfoTileWidget(
                                                tint: const Color(0x00000000),
                                                icon: Icon(
                                                  Icons.favorite_border_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .secondaryText,
                                                  size: 20.0,
                                                ),
                                                label:
                                                    "$partnerName's Love Languages",
                                                value: partnerData != null &&
                                                        partnerData
                                                            .loveLanguages
                                                            .isNotEmpty
                                                    ? partnerData.loveLanguages
                                                        .join(' & ')
                                                    : 'Not set yet',
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                context.pushNamed(
                                                    PlanningListsWidget
                                                        .routeName);
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel3,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: const Color(0x00000000),
                                                  icon: Icon(
                                                    Icons.auto_awesome_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label: 'Shared Bucket List',
                                                  value:
                                                      '$remainingItems items remaining',
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                await _showMilestonePicker(
                                                    coupleData);
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel4,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: FlutterFlowTheme.of(
                                                          context)
                                                      .tertiary,
                                                  icon: Icon(
                                                    Icons.psychology_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label:
                                                      'Relationship Milestone',
                                                  value: coupleData
                                                          ?.relationshipDuration ??
                                                      'Connected',
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              splashColor: Colors.transparent,
                                              focusColor: Colors.transparent,
                                              hoverColor: Colors.transparent,
                                              highlightColor:
                                                  Colors.transparent,
                                              onTap: () async {
                                                await _showStartDatePicker(
                                                    coupleData);
                                              },
                                              child: wrapWithModel(
                                                model: _model.infoTileModel5,
                                                updateCallback: () =>
                                                    safeSetState(() {}),
                                                child: InfoTileWidget(
                                                  tint: const Color(0x00000000),
                                                  icon: Icon(
                                                    Icons.calendar_today_rounded,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryText,
                                                    size: 20.0,
                                                  ),
                                                  label: 'Relationship Since',
                                                  value: coupleData
                                                              ?.relationshipStartDate !=
                                                          null
                                                      ? dateTimeFormat(
                                                          'MMMM d, yyyy',
                                                          coupleData!
                                                              .relationshipStartDate!)
                                                      : 'Tap to set',
                                                ),
                                              ),
                                            ),
                                          ].divide(const SizedBox(height: 16.0)),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Shared Goals',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .titleMedium
                                                      .override(
                                                        font: GoogleFonts
                                                            .plusJakartaSans(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .titleMedium
                                                                  .fontStyle,
                                                        ),
                                                        letterSpacing: 0.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .titleMedium
                                                                .fontStyle,
                                                        lineHeight: 1.4,
                                                      ),
                                                ),
                                              ],
                                            ),
                                            if (coupleData?.primaryGoals !=
                                                    null &&
                                                coupleData!
                                                    .primaryGoals.isNotEmpty)
                                              ...coupleData.primaryGoals.map(
                                                  (goal) => wrapWithModel(
                                                        model: _model
                                                            .goalProgressModel1,
                                                        updateCallback: () =>
                                                            safeSetState(() {}),
                                                        child:
                                                            GoalProgressWidget(
                                                          title: goal,
                                                          deadline:
                                                              'Active Focus',
                                                          progress: 0.5,
                                                        ),
                                                      ))
                                            else
                                              Text(
                                                'No goals set yet.',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .bodyMedium,
                                              ),
                                          ].divide(const SizedBox(height: 16.0)),
                                        ),
                                        const SizedBox(height: 32.0),
                                      ].divide(const SizedBox(height: 32.0)),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
