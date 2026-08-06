import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_passcode_model.dart';
export 'app_passcode_model.dart';

enum AppPasscodeMode { create, verify, disable }

class AppPasscodeWidget extends StatefulWidget {
  const AppPasscodeWidget({
    super.key,
    required this.mode,
    this.onSuccess,
  });

  final AppPasscodeMode mode;
  final VoidCallback? onSuccess;

  static String routeName = 'AppPasscode';
  static String routePath = '/appPasscode';

  @override
  State<AppPasscodeWidget> createState() => _AppPasscodeWidgetState();
}

class _AppPasscodeWidgetState extends State<AppPasscodeWidget> {
  late AppPasscodeModel _model;
  String _tempPasscode = '';
  bool _isConfirming = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AppPasscodeModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _onNumberPressed(String number) {
    if (_model.pinController!.text.length < 4) {
      setState(() {
        _model.pinController!.text += number;
        _error = '';
      });

      if (_model.pinController!.text.length == 4) {
        _handleComplete();
      }
    }
  }

  void _onDelete() {
    if (_model.pinController!.text.isNotEmpty) {
      setState(() {
        _model.pinController!.text = _model.pinController!.text
            .substring(0, _model.pinController!.text.length - 1);
      });
    }
  }

  void _handleComplete() {
    final enteredPin = _model.pinController!.text;
    final appState = FFAppState();

    if (widget.mode == AppPasscodeMode.create) {
      if (!_isConfirming) {
        setState(() {
          _tempPasscode = enteredPin;
          _isConfirming = true;
          _model.pinController!.clear();
        });
      } else {
        if (enteredPin == _tempPasscode) {
          appState.appPasscode = enteredPin;
          appState.isPasscodeEnabled = true;
          appState.isAppUnlocked = true;
          if (widget.onSuccess != null) {
            widget.onSuccess!();
          } else {
            context.safePop();
          }
        } else {
          setState(() {
            _error = 'Passcodes do not match. Try again.';
            _isConfirming = false;
            _tempPasscode = '';
            _model.pinController!.clear();
          });
        }
      }
    } else if (widget.mode == AppPasscodeMode.verify ||
        widget.mode == AppPasscodeMode.disable) {
      if (enteredPin == appState.appPasscode) {
        if (widget.mode == AppPasscodeMode.disable) {
          appState.isPasscodeEnabled = false;
          appState.appPasscode = '';
        }
        appState.isAppUnlocked = true;
        if (widget.onSuccess != null) {
          widget.onSuccess!();
        } else {
          context.safePop();
        }
      } else {
        setState(() {
          _error = 'Incorrect Passcode';
          _model.pinController!.clear();
        });
      }
    }
  }

  Widget _buildKey(String label, {VoidCallback? onPressed, IconData? icon}) {
    return InkWell(
      onTap: onPressed ?? () => _onNumberPressed(label),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: FlutterFlowTheme.of(context).primaryBackground,
        ),
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, color: FlutterFlowTheme.of(context).primaryText, size: 28)
            : Text(
                label,
                style: FlutterFlowTheme.of(context).headlineMedium.override(
                      font: GoogleFonts.outfit(),
                      fontWeight: FontWeight.w600,
                    ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Enter Passcode';
    if (widget.mode == AppPasscodeMode.create) {
      title = _isConfirming ? 'Confirm Passcode' : 'Create Passcode';
    } else if (widget.mode == AppPasscodeMode.disable) {
      title = 'Verify to Disable';
    }

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            if (Navigator.canPop(context) && widget.mode != AppPasscodeMode.verify)
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => context.safePop(),
                  ),
                ),
              ),
            const Spacer(),
            Icon(
              Icons.lock_rounded,
              size: 64,
              color: FlutterFlowTheme.of(context).primary,
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: FlutterFlowTheme.of(context).headlineSmall.override(
                    font: GoogleFonts.outfit(),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please enter your 4-digit PIN',
              style: FlutterFlowTheme.of(context).labelMedium,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                bool isFilled = _model.pinController!.text.length > index;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled
                        ? FlutterFlowTheme.of(context).primary
                        : FlutterFlowTheme.of(context).alternate,
                    border: Border.all(
                      color: FlutterFlowTheme.of(context).primary,
                      width: 1,
                    ),
                  ),
                );
              }),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Text(
                  _error,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.outfit(),
                        color: FlutterFlowTheme.of(context).error,
                      ),
                ),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildKey('1'),
                      _buildKey('2'),
                      _buildKey('3'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildKey('4'),
                      _buildKey('5'),
                      _buildKey('6'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildKey('7'),
                      _buildKey('8'),
                      _buildKey('9'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 80),
                      _buildKey('0'),
                      _buildKey('', icon: Icons.backspace_rounded, onPressed: _onDelete),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
