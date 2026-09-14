import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/profile_header/profile_header_widget.dart';
import '/components/info_tile/info_tile_widget.dart';
import '/components/goal_progress/goal_progress_widget.dart';
import '/components/bottom_nav/bottom_nav_widget.dart';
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
import 'package:provider/provider.dart';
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

  Future<void> _updateCouplePhoto(DocumentReference? coupleRef) async {
    if (coupleRef == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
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
    final nicknameController =
        TextEditingController(text: currentUserDocument?.partnerNickname ?? '');

    final response = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Partner Nickname'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Set a special nickname for your partner.'),
            const SizedBox(height: 16),
            TextField(
              controller: nicknameController,
              decoration: const InputDecoration(
                hintText: 'Enter nickname...',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save')),
        ],
      ),
    );

    if (response == true) {
      await currentUserReference!
          .update({'partner_nickname': nicknameController.text.trim()});
    }
  }

  Future<void> _updatePartnerPreferredPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading partner photo...')),
      );
    }

    try {
      final storageRef = FirebaseStorage.instance.ref().child(
          'users/$currentUserUid/partner_photo_${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = storageRef.putFile(File(pickedFile.path));
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await currentUserReference!.update({
        'partner_photo_url': downloadUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Partner photo updated!')),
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
    final languages = [
      'Words of Affirmation',
      'Acts of Service',
      'Receiving Gifts',
      'Quality Time',
      'Physical Touch'
    ];

    final selected = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        final current =
            List<String>.from(currentUserDocument?.loveLanguages ?? []);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Love Languages',
                    style: FlutterFlowTheme.of(context).headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select up to 2 primary languages.',
                    style: FlutterFlowTheme.of(context).labelMedium,
                  ),
                  const SizedBox(height: 16),
                  ...languages.map((l) => CheckboxListTile(
                        title: Text(l,
                            style: FlutterFlowTheme.of(context).bodyLarge),
                        value: current.contains(l),
                        onChanged: (val) {
                          setModalState(() {
                            if (val == true) {
                              if (current.length < 2) current.add(l);
                            } else {
                              current.remove(l);
                            }
                          });
                        },
                      )),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, current),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FlutterFlowTheme.of(context).primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25)),
                      ),
                      child: const Text('Save Selection',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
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
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Relationship Milestone',
                style: FlutterFlowTheme.of(context).headlineSmall),
            const SizedBox(height: 16),
            ...milestones.map((m) => ListTile(
                  title: Text(m, style: FlutterFlowTheme.of(context).bodyLarge),
                  trailing: coupleData.relationshipDuration == m
                      ? Icon(Icons.check_circle_rounded,
                          color: FlutterFlowTheme.of(context).primary)
                      : null,
                  onTap: () => Navigator.pop(context, m),
                )),
            const SizedBox(height: 24),
          ],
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
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        bottomNavigationBar: wrapWithModel(
          model: _model.bottomNavModel,
          updateCallback: () => safeSetState(() {}),
          child: const BottomNavWidget(),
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
                                Expanded(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      FlutterFlowIconButton(
                                        borderRadius: 8.0,
                                        buttonSize: 40.0,
                                        fillColor: Colors.transparent,
                                        icon: Icon(
                                          Icons.arrow_back_ios_new_rounded,
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                          size: 24.0,
                                        ),
                                        onPressed: () async {
                                          context.safePop();
                                        },
                                      ),
                                      const SizedBox(width: 8.0),
                                      Expanded(
                                        child: Text(
                                          'Our Profile',
                                          style: FlutterFlowTheme.of(context)
                                              .headlineSmall,
                                        ),
                                      ),
                                    ],
                                  ),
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
                                    context.pushNamed(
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
                                  builder: (context, listSnapshot) {
                                    final allListItems = listSnapshot.data ?? [];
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
