import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/button/button_widget.dart';
import '/components/settings_group/settings_group_widget.dart';
import '/components/settings_group2/settings_group2_widget.dart';
import '/components/settings_group4/settings_group4_widget.dart';
import '/components/premium_paywall/premium_paywall_widget.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'settings_privacy_model.dart';
export 'settings_privacy_model.dart';

class SettingsPrivacyWidget extends StatefulWidget {
  const SettingsPrivacyWidget({super.key});

  static String routeName = 'SettingsPrivacy';
  static String routePath = '/settingsPrivacy';

  @override
  State<SettingsPrivacyWidget> createState() => _SettingsPrivacyWidgetState();
}

class _SettingsPrivacyWidgetState extends State<SettingsPrivacyWidget> {
  late SettingsPrivacyModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SettingsPrivacyModel());
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  void _validatePremiumFeatures(bool isPremium) {
    if (!isPremium) {
      if (FlutterFlowTheme.themeVariant != 'Default' ||
          FFAppState().isPasscodeEnabled) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (FlutterFlowTheme.themeVariant != 'Default') {
            setThemeVariantSetting(context, 'Default', mode: ThemeMode.light);
          }
          if (FFAppState().isPasscodeEnabled) {
            FFAppState().update(() {
              FFAppState().isPasscodeEnabled = false;
            });
          }
        });
      }
    }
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
          selectedPage: 'SettingsPrivacy',
        ),
        body: AuthUserStreamWidget(
          builder: (context) {
            final partnerId = currentUserDocument?.partnerId ?? '';
            final coupleRef = currentUserDocument?.coupleRef;

            return StreamBuilder<CouplesRecord>(
              stream: coupleRef != null
                  ? CouplesRecord.getDocument(coupleRef)
                  : const Stream.empty(),
              builder: (context, coupleSnapshot) {
                final coupleData = coupleSnapshot.data;
                _validatePremiumFeatures(coupleData?.isPremium ?? false);

                return StreamBuilder<UsersRecord>(
                  stream: partnerId.isNotEmpty
                      ? UsersRecord.getDocument(
                          UsersRecord.collection.doc(partnerId))
                      : const Stream.empty(),
                  builder: (context, partnerSnapshot) {
                    final partnerData = partnerSnapshot.data;
                    final partnerName = partnerData?.displayName ?? 'Partner';

                    return Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        const SizedBox(
                          width: 0.0,
                          height: 0.0,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            primary: false,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      20.0, 32.0, 20.0, 20.0),
                                  child: SafeArea(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        FlutterFlowIconButton(
                                          borderRadius: 8.0,
                                          buttonSize: 40.0,
                                          fillColor: Colors.transparent,
                                          icon: const Icon(
                                            Icons.menu_rounded,
                                            size: 24.0,
                                          ),
                                          onPressed: () async {
                                            scaffoldKey.currentState!
                                                .openDrawer();
                                          },
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Settings',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .bodyMedium
                                                    .override(
                                                      font: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontStyle,
                                                      ),
                                                      color: FlutterFlowTheme.of(
                                                              context)
                                                          .primaryText,
                                                      fontSize: 32.0,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontStyle,
                                                      lineHeight: 1.6,
                                                    ),
                                              ),
                                              Text(
                                                'Manage your private digital home',
                                                style: FlutterFlowTheme.of(
                                                        context)
                                                    .bodyMedium
                                                    .override(
                                                      font: GoogleFonts.outfit(
                                                        fontWeight:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontWeight,
                                                        fontStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .bodyMedium
                                                                .fontStyle,
                                                      ),
                                                      color: FlutterFlowTheme.of(
                                                              context)
                                                          .secondaryText,
                                                      letterSpacing: 0.0,
                                                      fontWeight:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontWeight,
                                                      fontStyle:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .bodyMedium
                                                              .fontStyle,
                                                      lineHeight: 1.6,
                                                    ),
                                              ),
                                            ].divide(const SizedBox(
                                                height: 4.0)),
                                          ),
                                        ),
                                      ].divide(const SizedBox(width: 16.0)),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      20.0, 0.0, 20.0, 40.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: FlutterFlowTheme.of(context)
                                              .tertiary,
                                          borderRadius:
                                              BorderRadius.circular(32.0),
                                          shape: BoxShape.rectangle,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(24.0),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                width: 48.0,
                                                height: 48.0,
                                                decoration: BoxDecoration(
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .background15,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          24.0),
                                                  shape: BoxShape.rectangle,
                                                ),
                                                alignment:
                                                    const AlignmentDirectional(
                                                        0.0, 0.0),
                                                child: Icon(
                                                  Icons.auto_awesome_rounded,
                                                  color: FlutterFlowTheme.of(
                                                          context)
                                                      .primaryBackground,
                                                  size: 24.0,
                                                ),
                                              ),
                                              Expanded(
                                                flex: 1,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      coupleData?.isPremium ==
                                                              true
                                                          ? 'MyLuv Premium'
                                                          : 'MyLuv Basic',
                                                      style: FlutterFlowTheme.of(
                                                              context)
                                                          .titleMedium
                                                          .override(
                                                            font: GoogleFonts
                                                                .plusJakartaSans(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleMedium
                                                                      .fontStyle,
                                                            ),
                                                            color:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .primaryBackground,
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
                                                    Text(
                                                      coupleData?.isPremium ==
                                                              true
                                                          ? 'Full access unlocked'
                                                          : 'Upgrade to unlock all features',
                                                      style: FlutterFlowTheme.of(
                                                              context)
                                                          .bodySmall
                                                          .override(
                                                            font: GoogleFonts
                                                                .outfit(
                                                              fontWeight:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodySmall
                                                                      .fontWeight,
                                                              fontStyle:
                                                                  FlutterFlowTheme.of(
                                                                          context)
                                                                      .bodySmall
                                                                      .fontStyle,
                                                            ),
                                                            color:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .background80,
                                                            letterSpacing: 0.0,
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodySmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodySmall
                                                                    .fontStyle,
                                                            lineHeight: 1.5,
                                                          ),
                                                    ),
                                                  ].divide(const SizedBox(
                                                      height: 4.0)),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () async {
                                                  await showModalBottomSheet(
                                                    context: context,
                                                    isScrollControlled: true,
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    builder: (context) =>
                                                        PremiumPaywallWidget(
                                                      coupleRef: coupleRef!,
                                                      isPremium: coupleData
                                                              ?.isPremium ??
                                                          false,
                                                    ),
                                                  );
                                                },
                                                child: Text(
                                                  'Manage',
                                                  style: FlutterFlowTheme.of(
                                                          context)
                                                      .bodySmall
                                                      .override(
                                                        font: GoogleFonts
                                                            .outfit(),
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .primaryBackground,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                      ),
                                                ),
                                              ),
                                            ].divide(const SizedBox(
                                                width: 16.0)),
                                          ),
                                        ),
                                      ),
                                      wrapWithModel(
                                        model: _model.settingsGroupModel,
                                        updateCallback: () =>
                                            safeSetState(() {}),
                                        child: SettingsGroupWidget(
                                          title: 'RELATIONSHIP',
                                          isPartnerConnected:
                                              partnerId.isNotEmpty,
                                          partnerName: partnerName,
                                          anniversaryDate: coupleData
                                              ?.relationshipStartDate,
                                          onDisconnect: () async {
                                            final confirm =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text(
                                                    'Disconnect Partner'),
                                                content: const Text(
                                                    'Are you sure you want to disconnect from your partner? This will also remove your shared space.'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            context, false),
                                                    child: const Text('Cancel'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                            context, true),
                                                    child: const Text(
                                                        'Disconnect',
                                                        style: TextStyle(
                                                            color: Colors.red)),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm == true) {
                                              // Basic disconnect logic
                                              final partnerRef =
                                                  UsersRecord.collection
                                                      .doc(partnerId);
                                              final coupleRef =
                                                  currentUserDocument!
                                                      .coupleRef;

                                              await currentUserReference!
                                                  .update({
                                                'partnerId': '',
                                                'couple_ref': null,
                                                'connection_status': '',
                                              });

                                              await partnerRef.update({
                                                'partnerId': '',
                                                'couple_ref': null,
                                                'connection_status': '',
                                              });

                                              if (coupleRef != null) {
                                                await coupleRef.delete();
                                              }

                                              if (context.mounted) {
                                                context.goNamed(
                                                    OnboardingEntryWidget
                                                        .routeName);
                                              }
                                            }
                                          },
                                        ),
                                      ),
                                      wrapWithModel(
                                        model: _model.settingsGroupSecModel,
                                        updateCallback: () =>
                                            safeSetState(() {}),
                                        child: SettingsGroup2Widget(
                                          title: 'PRIVACY & SECURITY',
                                          isPremium:
                                              coupleData?.isPremium ?? false,
                                          coupleRef: coupleRef,
                                        ),
                                      ),
                                      wrapWithModel(
                                        model: _model.settingsGroupAccModel,
                                        updateCallback: () =>
                                            safeSetState(() {}),
                                        child: SettingsGroup4Widget(
                                          title: 'ACCOUNT',
                                          isPremium:
                                              coupleData?.isPremium ?? false,
                                          coupleRef: coupleRef,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsetsDirectional
                                            .fromSTEB(0.0, 12.0, 0.0, 0.0),
                                        child: InkWell(
                                          splashColor: Colors.transparent,
                                          focusColor: Colors.transparent,
                                          hoverColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          onTap: () async {
                                            await authManager.signOut();
                                            if (context.mounted) {
                                              context.goNamed(
                                                  OnboardingEntryWidget
                                                      .routeName);
                                            }
                                          },
                                          child: wrapWithModel(
                                            model: _model.buttonModel1,
                                            updateCallback: () =>
                                                safeSetState(() {}),
                                            child: ButtonWidget(
                                              icon: Icon(
                                                Icons.logout_rounded,
                                                color: FlutterFlowTheme.of(
                                                        context)
                                                    .primaryText,
                                                size: 24.0,
                                              ),
                                              iconPresent: true,
                                              iconEndPresent: false,
                                              content: 'Log Out',
                                              variant: 'ghost',
                                              size: 'medium',
                                              fullWidth: true,
                                              loading: false,
                                              disabled: false,
                                            ),
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        splashColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        onTap: () async {
                                          final confirm =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text(
                                                  'Delete Account'),
                                              content: const Text(
                                                  'Are you sure you want to permanently delete your account? This action cannot be undone and you will lose all your data.'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, true),
                                                  child: const Text(
                                                      'Delete Account',
                                                      style: TextStyle(
                                                          color: Colors.red)),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirm == true) {
                                            // 1. Handle Disconnection logic first
                                            if (partnerId.isNotEmpty) {
                                              final partnerRef =
                                                  UsersRecord.collection
                                                      .doc(partnerId);
                                              await partnerRef.update({
                                                'partnerId': '',
                                                'couple_ref': null,
                                                'connection_status': '',
                                              });
                                            }

                                            // 2. Delete User Document
                                            await currentUserReference!
                                                .delete();

                                            // 3. Delete Auth Account
                                            await authManager
                                                .deleteUser(context);

                                            if (context.mounted) {
                                              context.goNamed(
                                                  OnboardingEntryWidget
                                                      .routeName);
                                            }
                                          }
                                        },
                                        child: wrapWithModel(
                                          model: _model.buttonModel2,
                                          updateCallback: () =>
                                              safeSetState(() {}),
                                          child: ButtonWidget(
                                            icon: Icon(
                                              Icons.delete_forever_rounded,
                                              color: FlutterFlowTheme.of(
                                                      context)
                                                  .onError,
                                              size: 24.0,
                                            ),
                                            iconPresent: true,
                                            iconEndPresent: false,
                                            content: 'Delete Account',
                                            variant: 'destructive',
                                            size: 'small',
                                            fullWidth: false,
                                            loading: false,
                                            disabled: false,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        alignment: const AlignmentDirectional(
                                            0.0, 0.0),
                                        child: Padding(
                                          padding: const EdgeInsets.all(24.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Version 1.2.0 (Build 44)',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .override(
                                                          font: GoogleFonts
                                                              .outfit(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontStyle,
                                                          ),
                                                          color:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .accent3,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontStyle,
                                                          lineHeight: 1.2,
                                                        ),
                                              ),
                                              Text(
                                                'Made with love for you two',
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .labelSmall
                                                        .override(
                                                          font: GoogleFonts
                                                              .outfit(
                                                            fontWeight:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmall
                                                                    .fontWeight,
                                                            fontStyle:
                                                                FontStyle.italic,
                                                          ),
                                                          color:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .accent3,
                                                          letterSpacing: 0.0,
                                                          fontWeight:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelSmall
                                                                  .fontWeight,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          lineHeight: 1.2,
                                                        ),
                                              ),
                                            ].divide(const SizedBox(
                                                height: 4.0)),
                                          ),
                                        ),
                                      ),
                                    ].divide(const SizedBox(height: 24.0)),
                                  ),
                                ),
                              ],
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
    );
  }
}
