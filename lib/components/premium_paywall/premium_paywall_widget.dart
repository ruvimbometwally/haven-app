import 'package:purchases_flutter/purchases_flutter.dart';
import '/auth/firebase_auth/subscription_manager.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/components/button/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'premium_paywall_model.dart';
export 'premium_paywall_model.dart';

class PremiumPaywallWidget extends StatefulWidget {
  const PremiumPaywallWidget({
    super.key,
    required this.coupleRef,
    this.isPremium = false,
  });

  final DocumentReference coupleRef;
  final bool isPremium;

  @override
  State<PremiumPaywallWidget> createState() => _PremiumPaywallWidgetState();
}

class _PremiumPaywallWidgetState extends State<PremiumPaywallWidget> {
  late PremiumPaywallModel _model;
  String _selectedPlan = 'annual';
  Offerings? _offerings;
  bool _isLoading = true;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PremiumPaywallModel());
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    setState(() => _isLoading = true);
    final offerings = await subscriptionManager.getOfferings();
    if (mounted) {
      setState(() {
        _offerings = offerings;
        _isLoading = false;
      });
    }
  }

  Package? get _selectedPackage {
    if (_offerings?.current == null) return null;
    if (_selectedPlan == 'monthly') {
      return _offerings!.current!.monthly;
    } else {
      return _offerings!.current!.annual;
    }
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32.0)),
      ),
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 40.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).alternate,
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),
                Text(
                  widget.isPremium ? 'TrueLuv Premium' : 'Unlock TrueLuv Premium',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).headlineSmall.override(
                        font: GoogleFonts.plusJakartaSans(),
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  'One plan for both of you.',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).secondaryText,
                      ),
                ),
                const SizedBox(height: 32.0),
                _buildFeatureItem(
                  context,
                  Icons.all_inclusive_rounded,
                  'Unlimited Memories',
                  'Save every moment in your shared scrapbook.',
                ),
                const SizedBox(height: 16.0),
                _buildFeatureItem(
                  context,
                  Icons.palette_rounded,
                  'Custom Aesthetics',
                  'Exclusive themes like Romantic Rose & Dreamy Lavender.',
                ),
                const SizedBox(height: 16.0),
                _buildFeatureItem(
                  context,
                  Icons.security_rounded,
                  'Privacy Plus',
                  'App-wide passcode and biometric security lock.',
                ),
                const SizedBox(height: 16.0),
                _buildFeatureItem(
                  context,
                  Icons.event_repeat_rounded,
                  'Advanced Planning',
                  'Recurring events and deep calendar integration.',
                ),
                const SizedBox(height: 32.0),
                Container(
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).primaryBackground,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: FlutterFlowTheme.of(context).alternate,
                      width: 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Basic Plan Limitations:',
                          style: FlutterFlowTheme.of(context).bodySmall.override(
                                font: GoogleFonts.outfit(),
                                fontWeight: FontWeight.bold,
                                color: FlutterFlowTheme.of(context).secondaryText,
                              ),
                        ),
                        const SizedBox(height: 8.0),
                        _buildLimitationItem(context, 'Max 4 memories in scrapbook'),
                        _buildLimitationItem(context, 'Standard "Classic" theme only'),
                        _buildLimitationItem(context, 'No recurring calendar events'),
                        _buildLimitationItem(context, 'No app-wide passcode lock'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40.0),
                Row(
                  children: [
                    Expanded(
                      child: _buildPlanCard(
                        'Monthly',
                        _offerings?.current?.monthly?.storeProduct.priceString ??
                            '\$4.99',
                        '/ month',
                        _selectedPlan == 'monthly',
                        () => setState(() => _selectedPlan = 'monthly'),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: _buildPlanCard(
                        'Annual',
                        _offerings?.current?.annual?.storeProduct.priceString ??
                            '\$49.99',
                        '/ year',
                        _selectedPlan == 'annual',
                        () => setState(() => _selectedPlan = 'annual'),
                        tag: 'Save 20%',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32.0),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  InkWell(
                    onTap: () async {
                      if (_selectedPackage == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Product not available. Please try again later.')),
                        );
                        return;
                      }

                      setState(() => _isLoading = true);
                      final success = await subscriptionManager.purchasePackage(
                          _selectedPackage!, widget.coupleRef);
                      if (mounted) {
                        setState(() => _isLoading = false);
                        if (success) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: const Text('Welcome to TrueLuv Premium!')),
                          );
                        }
                      }
                    },
                    child: wrapWithModel(
                      model: _model.buttonModel,
                      updateCallback: () => safeSetState(() {}),
                      child: ButtonWidget(
                        content: widget.isPremium
                            ? 'Update Subscription'
                            : 'Subscribe Now',
                        variant: 'primary',
                        size: 'large',
                        fullWidth: true,
                        loading: _isLoading,
                      ),
                    ),
                  ),
                if (widget.isPremium)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: InkWell(
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Downgrade to Basic'),
                            content: const Text(
                                'Are you sure you want to downgrade? You will lose access to premium themes, unlimited memories, and security features.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Downgrade',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await widget.coupleRef.update({'is_premium': false});
                          // Reset premium features
                          if (FlutterFlowTheme.themeVariant != 'Default') {
                            setThemeVariantSetting(context, 'Default',
                                mode: ThemeMode.light);
                          }
                          if (FFAppState().isPasscodeEnabled) {
                            FFAppState().update(() {
                              FFAppState().isPasscodeEnabled = false;
                            });
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Plan downgraded to Basic')),
                            );
                          }
                        }
                      },
                      child: wrapWithModel(
                        model: ButtonModel(),
                        updateCallback: () {},
                        child: const ButtonWidget(
                          content: 'Downgrade to Basic',
                          variant: 'outline',
                          size: 'small',
                          fullWidth: true,
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Center(
                      child: TextButton(
                        onPressed: () async {
                          setState(() => _isLoading = true);
                          final success = await subscriptionManager
                              .restorePurchases(widget.coupleRef);
                          if (mounted) {
                            setState(() => _isLoading = false);
                            if (success) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Purchases restored!')),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('No previous purchases found.')),
                              );
                            }
                          }
                        },
                        child: Text(
                          'Restore Purchases',
                          style: FlutterFlowTheme.of(context).labelSmall.override(
                                font: GoogleFonts.outfit(),
                                color: FlutterFlowTheme.of(context).secondaryText,
                                decoration: TextDecoration.underline,
                              ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16.0),
                Text(
                  'Payment will be charged to your App Store account.',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).labelSmall.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).secondaryText,
                      ),
                ),
                const SizedBox(height: 24.0),
              ],
            ),
          ),
          Positioned(
            top: 48.0,
            right: 16.0,
            child: IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: FlutterFlowTheme.of(context).secondaryText,
                size: 28.0,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitationItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          Icon(Icons.remove_circle_outline_rounded,
              size: 14, color: FlutterFlowTheme.of(context).secondaryText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    font: GoogleFonts.outfit(),
                    color: FlutterFlowTheme.of(context).secondaryText,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
      BuildContext context, IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).accent1,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: FlutterFlowTheme.of(context).primary, size: 20),
        ),
        const SizedBox(width: 16.0),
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
                style: FlutterFlowTheme.of(context).labelSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(
      String title, String price, String period, bool isSelected, VoidCallback onTap,
      {String? tag}) {
    final theme = FlutterFlowTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryBackground : theme.secondaryBackground,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isSelected ? theme.primary : theme.alternate,
            width: 2.0,
          ),
        ),
        child: Column(
          children: [
            if (tag != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: theme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: theme.labelSmall.override(
                    font: GoogleFonts.outfit(),
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            Text(
              title,
              style: theme.labelMedium.override(
                font: GoogleFonts.outfit(),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: theme.titleLarge.override(
                    font: GoogleFonts.plusJakartaSans(),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              period,
              style: theme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
