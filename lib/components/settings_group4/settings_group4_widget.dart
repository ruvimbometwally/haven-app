import '/components/settings_tile/settings_tile_widget.dart';
import '/components/premium_paywall/premium_paywall_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'settings_group4_model.dart';
export 'settings_group4_model.dart';

class SettingsGroup4Widget extends StatefulWidget {
  const SettingsGroup4Widget({
    super.key,
    String? title,
    bool? isPremium,
    this.coupleRef,
  })  : title = title ?? 'ACCOUNT',
        isPremium = isPremium ?? false;

  final String title;
  final bool isPremium;
  final DocumentReference? coupleRef;

  @override
  State<SettingsGroup4Widget> createState() => _SettingsGroup4WidgetState();
}

class _SettingsGroup4WidgetState extends State<SettingsGroup4Widget> {
  late SettingsGroup4Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SettingsGroup4Model());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  Future<void> _showThemePicker() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select App Theme',
              style: FlutterFlowTheme.of(context).headlineSmall.override(
                    font: GoogleFonts.outfit(),
                    fontWeight: FontWeight.bold,
                    color: FlutterFlowTheme.of(context).primaryText,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text('Light',
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).primaryText,
                      )),
              leading: Icon(Icons.light_mode_rounded,
                  color: FlutterFlowTheme.of(context).primaryText),
              trailing: (FlutterFlowTheme.themeVariant == 'Default' &&
                      FlutterFlowTheme.themeMode == ThemeMode.light)
                  ? Icon(Icons.check_circle_rounded,
                      color: FlutterFlowTheme.of(context).primary)
                  : null,
              onTap: () {
                setThemeVariantSetting(context, 'Default',
                    mode: ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('Dark',
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).primaryText,
                      )),
              leading: Icon(Icons.dark_mode_rounded,
                  color: FlutterFlowTheme.of(context).primaryText),
              trailing: (FlutterFlowTheme.themeVariant == 'Default' &&
                      FlutterFlowTheme.themeMode == ThemeMode.dark)
                  ? Icon(Icons.check_circle_rounded,
                      color: FlutterFlowTheme.of(context).primary)
                  : null,
              onTap: () {
                setThemeVariantSetting(context, 'Default',
                    mode: ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              title: Text('Romantic Rose',
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).primaryText,
                      )),
              leading:
                  const Icon(Icons.favorite_rounded, color: Color(0xFFFF8FAB)),
              trailing: widget.isPremium
                  ? (FlutterFlowTheme.themeVariant == 'Romantic'
                      ? Icon(Icons.check_circle_rounded,
                          color: FlutterFlowTheme.of(context).primary)
                      : null)
                  : Icon(Icons.lock_outline_rounded,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      size: 20),
              onTap: () async {
                if (widget.isPremium) {
                  setThemeVariantSetting(context, 'Romantic',
                      mode: ThemeMode.light);
                  Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                  await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => PremiumPaywallWidget(
                      coupleRef: widget.coupleRef!,
                      isPremium: widget.isPremium,
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: Text('Dreamy Lavender',
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).primaryText,
                      )),
              leading: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFB79CED)),
              trailing: widget.isPremium
                  ? (FlutterFlowTheme.themeVariant == 'Lavender'
                      ? Icon(Icons.check_circle_rounded,
                          color: FlutterFlowTheme.of(context).primary)
                      : null)
                  : Icon(Icons.lock_outline_rounded,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      size: 20),
              onTap: () async {
                if (widget.isPremium) {
                  setThemeVariantSetting(context, 'Lavender',
                      mode: ThemeMode.light);
                  Navigator.pop(context);
                } else {
                  Navigator.pop(context);
                  await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => PremiumPaywallWidget(
                      coupleRef: widget.coupleRef!,
                      isPremium: widget.isPremium,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(0.0, 4.0, 0.0, 0.0),
          child: Text(
            valueOrDefault<String>(
              widget.title,
              'ACCOUNT',
            ),
            style: FlutterFlowTheme.of(context).labelMedium.override(
                  font: GoogleFonts.outfit(
                    fontWeight:
                        FlutterFlowTheme.of(context).labelMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).labelMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).labelMedium.fontWeight,
                  fontStyle: FlutterFlowTheme.of(context).labelMedium.fontStyle,
                  lineHeight: 1.3,
                ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(24.0),
          child: Container(
            decoration: BoxDecoration(
              color: FlutterFlowTheme.of(context).secondaryBackground,
              borderRadius: BorderRadius.circular(24.0),
              shape: BoxShape.rectangle,
              border: Border.all(
                color: FlutterFlowTheme.of(context).alternate,
                width: 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    wrapWithModel(
                      model: _model.settingsTileModel1,
                      updateCallback: () => safeSetState(() {}),
                      child: SettingsTileWidget(
                        onTap: () async {
                          context.pushNamed(ProfileDetailsWidget.routeName);
                        },
                        icon: Icon(
                          Icons.person_outline_rounded,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 22.0,
                        ),
                        iconColor: FlutterFlowTheme.of(context).primaryText,
                        label: 'Profile Details',
                        value: '',
                        isLast: false,
                      ),
                    ),
                    wrapWithModel(
                      model: _model.settingsTileModel3,
                      updateCallback: () => safeSetState(() {}),
                      child: SettingsTileWidget(
                        onTap: () async {
                          await _showThemePicker();
                        },
                        icon: Icon(
                          Icons.palette_rounded,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 22.0,
                        ),
                        iconColor: FlutterFlowTheme.of(context).primaryText,
                        label: 'App Theme',
                        value: () {
                          if (FlutterFlowTheme.themeVariant == 'Romantic') {
                            return 'Romantic Rose';
                          }
                          if (FlutterFlowTheme.themeVariant == 'Lavender') {
                            return 'Dreamy Lavender';
                          }
                          switch (FlutterFlowTheme.themeMode) {
                            case ThemeMode.light:
                              return 'Light';
                            case ThemeMode.dark:
                              return 'Dark';
                            case ThemeMode.system:
                              return 'Light'; // Defaulting system to Light in display if we don't allow it explicitly
                          }
                        }(),
                        isLast: false,
                      ),
                    ),
                    wrapWithModel(
                      model: _model.settingsTileModel4,
                      updateCallback: () => safeSetState(() {}),
                      child: SettingsTileWidget(
                        onTap: () async {
                          context.pushNamed(AboutUsWidget.routeName);
                        },
                        icon: Icon(
                          Icons.info_outline_rounded,
                          color: FlutterFlowTheme.of(context).primaryText,
                          size: 22.0,
                        ),
                        iconColor: FlutterFlowTheme.of(context).primaryText,
                        label: 'About Us',
                        value: '',
                        isLast: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ].divide(const SizedBox(height: 16.0)),
    );
  }
}
