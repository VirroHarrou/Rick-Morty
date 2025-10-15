import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter/services.dart';
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? title;
  final Widget? action;

  const CustomAppBar({
    super.key,
    this.leading,
    this.title,
    this.action,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      flexibleSpace: _buildAppBarContent(isDark),
    );
  }

  Widget _buildAppBarContent(bool isDark) {
    return SizedBox(
      height: 115,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        child: Container(
          padding: const EdgeInsets.only(
            left: 16.0,
            right: 16.0,
          ),
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 1),
                blurRadius: 40,
                color: Colors.grey,
                inset: true,
              ),
              BoxShadow(
                offset: Offset(0, -82),
                blurRadius: 68,
                spreadRadius: -64,
                color: Colors.blueAccent,
                inset: true,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: [
              leading != null ? leading! : const SizedBox(width: 48),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.41,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    child: title!,
                  ),
                ),
              action != null ? action! : const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }
}
