import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'slurry_wordmark.dart';

class SlurryTopBar extends StatelessWidget {
  const SlurryTopBar({
    required this.contextLabel,
    this.onNotifications,
    this.onBack,
    this.onMore,
    super.key,
  });

  final String contextLabel;
  final VoidCallback? onNotifications;
  final VoidCallback? onBack;
  final VoidCallback? onMore;

  bool get _journalVariant => onBack != null;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: _journalVariant
                ? IconButton(
                    tooltip: 'Back',
                    onPressed: onBack,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    icon: const Icon(Icons.arrow_back, size: 21),
                  )
                : const SlurryWordmark(),
          ),
          Expanded(
            child: Center(
              child: Text(
                contextLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF777268),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: _journalVariant
                ? IconButton(
                    tooltip: 'More journal options',
                    onPressed: onMore,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                    icon: const Icon(Icons.more_horiz, size: 22),
                  )
                : IconButton(
                    tooltip: 'Notifications',
                    onPressed: onNotifications,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                    icon: SvgPicture.asset(
                      'assets/icons/bell.svg',
                      width: 21,
                      height: 21,
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}
