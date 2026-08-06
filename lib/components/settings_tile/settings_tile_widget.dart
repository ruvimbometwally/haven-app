import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'settings_tile_model.dart';
export 'settings_tile_model.dart';

class SettingsTileWidget extends StatefulWidget {
  const SettingsTileWidget({
    super.key,
    this.tapAction,
    this.icon,
    this.iconColor,
    this.label,
    this.value,
    this.isLast = false,
    this.onTap,
  });

  final String? tapAction;
  final Widget? icon;
  final Color? iconColor;
  final String? label;
  final String? value;
  final bool isLast;
  final Future Function()? onTap;

  @override
  State<SettingsTileWidget> createState() => _SettingsTileWidgetState();
}

class _SettingsTileWidgetState extends State<SettingsTileWidget> {
  late SettingsTileModel _model;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SettingsTileModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (widget.onTap != null) {
          await widget.onTap!();
        } else if (widget.tapAction == 'goBack') {
          context.safePop();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                if (widget.icon != null) widget.icon!,
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.label ?? 'Label',
                    style: FlutterFlowTheme.of(context).bodyLarge,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  widget.value ?? '',
                  style: FlutterFlowTheme.of(context).bodyMedium,
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          if (!widget.isLast)
            const Divider(
              height: 1,
              thickness: 1,
              indent: 56,
            ),
        ],
      ),
    );
  }
}
