import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';

class HomeParts extends StatefulWidget {
  final IconData icon;
  final String titil;
  final dynamic nextPage;
  const HomeParts({
    super.key,
    required this.icon,
    required this.titil,
    required this.nextPage,
  });

  @override
  State<HomeParts> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<HomeParts> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: InkWell(
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => widget.nextPage));
        },
        borderRadius: BorderRadius.circular(25),
        child: Card(
          elevation: isHovered ? 12 : 3,
          shadowColor: AppColors.accent.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(
              color: isHovered ? AppColors.accent : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 280,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isHovered
                    ? [AppColors.accent.withOpacity(0.1), Colors.white]
                    : [Colors.white, Colors.white],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  size: 65,
                  color: isHovered ? AppColors.accent : Colors.grey.shade700,
                ),
                const SizedBox(height: 15),
                Text(
                  widget.titil,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isHovered ? AppColors.accent : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
