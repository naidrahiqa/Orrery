import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import 'quick_add_sheet.dart';

/// Route host for the centre Quick Add action. It draws the dimmed scrim and
/// presents [QuickAddSheet] in a rounded surface sliding up from the bottom.
class QuickAddRoutePage extends StatelessWidget {
  const QuickAddRoutePage({super.key});

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final MediaQueryData media = MediaQuery.of(context);
    final double available =
        (media.size.height - media.viewInsets.bottom) * 0.92;
    final double maxHeight = available < 240 ? 240 : available;
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ModalBarrier(
            color: colors.scrim,
            dismissible: true,
            onDismiss: () {
              if (context.canPop()) context.pop();
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: Material(
                    color: colors.surface,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(OrreryRadius.sheet),
                      bottom: Radius.circular(OrreryRadius.sheet),
                    ),
                    child: SafeArea(top: false, child: const QuickAddSheet()),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
