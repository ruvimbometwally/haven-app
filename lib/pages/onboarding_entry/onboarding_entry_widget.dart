import '../../backend/schema/couples_record.dart';
import '../../backend/schema/users_record.dart';
import '../create_account/create_account_widget.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/components/button/button_widget.dart';
import '/components/onboarding_page/onboarding_page_widget.dart';
import '/components/progress_dots/progress_dots_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'onboarding_entry_model.dart';
export 'onboarding_entry_model.dart';

class OnboardingEntryWidget extends StatefulWidget {
  const OnboardingEntryWidget({super.key});

  static String routeName = 'OnboardingEntry';
  static String routePath = '/onboardingEntry';

  @override
  State<OnboardingEntryWidget> createState() => _OnboardingEntryWidgetState();
}

class _OnboardingEntryWidgetState extends State<OnboardingEntryWidget> {
  late OnboardingEntryModel _model;
  bool _isCheckingAuth = true;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => OnboardingEntryModel());

    // On page load, if user is already logged in, redirect based on connection status
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (loggedIn) {
        final userDoc = await UsersRecord.getDocumentOnce(
            UsersRecord.collection.doc(currentUserUid));

        if (userDoc.partnerId.isEmpty) {
          if (mounted) {
            context.goNamed(PartnerConnectionWidget.routeName);
          }
          return;
        }

        if (userDoc.coupleRef == null) {
          // Partner hasn't connected back yet
          if (mounted) {
            context.goNamed(PartnerConnectionWidget.routeName);
          }
          return;
        }

        final coupleDoc =
            await CouplesRecord.getDocumentOnce(userDoc.coupleRef!);
        if (coupleDoc.relationshipDuration.isEmpty) {
          if (mounted) {
            context.goNamed(RelationshipSetupWidget.routeName);
          }
        } else {
          if (mounted) {
            context.goNamed(HomeDashboardWidget.routeName);
          }
        }
      } else {
        setState(() {
          _isCheckingAuth = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAuth && loggedIn) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            const SizedBox(
              width: 0.0,
              height: 0.0,
            ),
            Expanded(
              child: Stack(
                alignment: const AlignmentDirectional(-1.0, -1.0),
                children: [
                  SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        wrapWithModel(
                          model: _model.onboardingPageModel,
                          updateCallback: () => safeSetState(() {}),
                          child: const OnboardingPageWidget(
                            imageDesc:
                                'https://firebasestorage.googleapis.com/v0/b/haven-ut6jze.firebasestorage.app/o/onBoarding_page.png?alt=media&token=31b6851f-185d-4404-94c8-2b72cdb9b524',
                            title:
                                'Welcome to your private relationship space.',
                            subtitle:
                                'A digital home designed exclusively for the two of you.',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment:
                                MainAxisAlignment.start,
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              wrapWithModel(
                                model: _model.progressDotsModel,
                                updateCallback: () =>
                                    safeSetState(() {}),
                                child: const ProgressDotsWidget(
                                  activeIndex: 0,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.start,
                                crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Grow intentionally every day',
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(
                                            context)
                                        .labelMedium
                                        .override(
                                          font: GoogleFonts.outfit(
                                            fontWeight:
                                                FontWeight.w500,
                                          ),
                                          color: FlutterFlowTheme.of(
                                                  context)
                                              .secondaryText,
                                          letterSpacing: 0.0,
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
                                          CreateAccountWidget
                                              .routeName);
                                    },
                                    child: wrapWithModel(
                                      model: _model.buttonModel1,
                                      updateCallback: () =>
                                          safeSetState(() {}),
                                      child: const ButtonWidget(
                                        iconPresent: false,
                                        iconEndPresent: false,
                                        content: 'Create Account',
                                        variant: 'primary',
                                        size: 'large',
                                        fullWidth: false,
                                        loading: false,
                                        disabled: false,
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
                                      context.pushNamed(
                                          LoginWidget.routeName);
                                    },
                                    child: wrapWithModel(
                                      model: _model.buttonModel2,
                                      updateCallback: () =>
                                          safeSetState(() {}),
                                      child: const ButtonWidget(
                                        iconPresent: false,
                                        iconEndPresent: false,
                                        content: 'Login',
                                        variant: 'outline',
                                        size: 'large',
                                        fullWidth: false,
                                        loading: false,
                                        disabled: false,
                                      ),
                                    ),
                                  ),
                                ].divide(const SizedBox(height: 16.0)),
                              ),
                            ].divide(const SizedBox(height: 24.0)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IgnorePointer(
                    child: Align(
                      alignment: const AlignmentDirectional(1.0, -1.0),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 48.0, 24.0, 0.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: 0.8,
                              child: Text(
                                'TrueLuv',
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      font: GoogleFonts.outfit(
                                        fontWeight: FontWeight.w800,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .primary,
                                      fontSize: 28.0,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w800,
                                      lineHeight: 1.6,
                                    ),
                              ),
                            ),
                            Container(
                              width: 44.0,
                              height: 44.0,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22.0),
                                child: Image.network(
                                  'https://firebasestorage.googleapis.com/v0/b/haven-ut6jze.firebasestorage.app/o/MyLuv_logo_final.png?alt=media&token=3cd7dab2-b9c6-495d-997e-247e9c0dc552',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ].divide(const SizedBox(width: 8.0)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
