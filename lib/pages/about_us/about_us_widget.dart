import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'about_us_model.dart';
export 'about_us_model.dart';

class AboutUsWidget extends StatefulWidget {
  const AboutUsWidget({super.key});

  static String routeName = 'AboutUs';
  static String routePath = '/aboutUs';

  @override
  State<AboutUsWidget> createState() => _AboutUsWidgetState();
}

class _AboutUsWidgetState extends State<AboutUsWidget> {
  late AboutUsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AboutUsModel());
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
        body: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Image.network(
                    'https://firebasestorage.googleapis.com/v0/b/haven-ut6jze.firebasestorage.app/o/myluvAboutUs.png?alt=media&token=22f71816-0893-4e61-824d-6033d3ab9838',
                    width: double.infinity,
                    height: 300.0,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    width: double.infinity,
                    height: 300.0,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          FlutterFlowTheme.of(context).primaryBackground,
                          Colors.transparent
                        ],
                        stops: const [0.0, 1.0],
                        begin: const AlignmentDirectional(0.0, 1.0),
                        end: const AlignmentDirectional(0, -1.0),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: FlutterFlowIconButton(
                        borderColor: Colors.transparent,
                        borderRadius: 30.0,
                        borderWidth: 1.0,
                        buttonSize: 44.0,
                        fillColor: Colors.white.withValues(alpha: 0.5),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 24.0,
                        ),
                        onPressed: () async {
                          context.safePop();
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to TrueLuv',
                      style: FlutterFlowTheme.of(context).headlineMedium.override(
                            font: GoogleFonts.plusJakartaSans(),
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'TrueLuv was created to be a private digital sanctuary—a place where the noise of the outside world fades away, leaving just the two of you.',
                      style: FlutterFlowTheme.of(context).bodyLarge.override(
                            font: GoogleFonts.outfit(),
                            color: FlutterFlowTheme.of(context).secondaryText,
                            lineHeight: 1.6,
                          ),
                    ),
                    const SizedBox(height: 32),
                    _buildValueItem(
                      context,
                      Icons.favorite_rounded,
                      'Intimacy',
                      'Built for deep connection, not for likes or external validation.',
                    ),
                    const SizedBox(height: 16),
                    _buildValueItem(
                      context,
                      Icons.shield_rounded,
                      'Privacy',
                      'Your shared space is yours alone. We protect your memories as if they were our own.',
                    ),
                    const SizedBox(height: 16),
                    _buildValueItem(
                      context,
                      Icons.auto_awesome_rounded,
                      'Simplicity',
                      'Tools that work for your relationship, without unnecessary clutter.',
                    ),
                    const SizedBox(height: 48),
                    Container(
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        borderRadius: BorderRadius.circular(24.0),
                        border: Border.all(
                          color: FlutterFlowTheme.of(context).alternate,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            _buildLinkItem(context, 'Privacy Policy', () async {
                              await launchURL('https://myluv-app.com/privacy');
                            }),
                            const Divider(),
                            _buildLinkItem(context, 'Terms of Service',
                                () async {
                              await launchURL('https://myluv-app.com/terms');
                            }),
                            const Divider(),
                            _buildLinkItem(context, 'Contact Support',
                                () async {
                              await launchURL('https://myluv-app.com/support');
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Version 1.2.0',
                            style: FlutterFlowTheme.of(context).labelSmall,
                          ),
                          Text(
                            'Made with love by the shasha apps Team',
                            style: FlutterFlowTheme.of(context).labelSmall.override(
                                  font: GoogleFonts.outfit(),
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 64),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildValueItem(
      BuildContext context, IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).accent1,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: FlutterFlowTheme.of(context).primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: FlutterFlowTheme.of(context).bodyLarge.override(
                      font: GoogleFonts.outfit(),
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                description,
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLinkItem(BuildContext context, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: FlutterFlowTheme.of(context).bodyMedium),
            Icon(
              Icons.chevron_right_rounded,
              color: FlutterFlowTheme.of(context).secondaryText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
