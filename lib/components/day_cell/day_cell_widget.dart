import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'day_cell_model.dart';
export 'day_cell_model.dart';

class DayCellWidget extends StatefulWidget {
  const DayCellWidget({
    super.key,
    bool? isSelected,
    String? day,
    bool? isToday,
    bool? hasEvent,
  })  : isSelected = isSelected ?? false,
        day = day ?? '14',
        isToday = isToday ?? false,
        hasEvent = hasEvent ?? false;

  final bool isSelected;
  final String day;
  final bool isToday;
  final bool hasEvent;

  @override
  State<DayCellWidget> createState() => _DayCellWidgetState();
}

class _DayCellWidgetState extends State<DayCellWidget> {
  late DayCellModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DayCellModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.0,
      decoration: BoxDecoration(
        color: widget.isSelected
            ? FlutterFlowTheme.of(context).primary
            : (widget.hasEvent
                ? FlutterFlowTheme.of(context).primary.withValues(alpha: 0.1)
                : Colors.transparent),
        borderRadius: BorderRadius.circular(12.0),
        shape: BoxShape.rectangle,
        border: Border.all(
          color: widget.isToday
              ? FlutterFlowTheme.of(context).primary
              : (widget.isSelected
                  ? FlutterFlowTheme.of(context).primary
                  : (widget.hasEvent
                      ? FlutterFlowTheme.of(context).primary
                      : Colors.transparent)),
          width: 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.day,
            style: FlutterFlowTheme.of(context).labelMedium.override(
                  font: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                  ),
                  color: widget.isSelected
                      ? Colors.white
                      : FlutterFlowTheme.of(context).primaryText,
                  letterSpacing: 0.0,
                  lineHeight: 1.3,
                ),
          ),
          if (widget.hasEvent)
            Container(
              width: 4.0,
              height: 4.0,
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? Colors.white
                    : FlutterFlowTheme.of(context).primary,
                shape: BoxShape.circle,
              ),
            ),
        ].divide(const SizedBox(height: 4.0)),
      ),
    );
  }
}
