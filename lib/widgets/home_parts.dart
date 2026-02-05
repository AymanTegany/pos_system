import 'package:flutter/material.dart';
import 'package:pos_system/helper.dart';

class HomeParts extends StatefulWidget {
  final String imagePath;
  final String titil;
  final dynamic nextPage;
  const HomeParts({
    super.key,
    required this.imagePath,
    required this.titil,
    required this.nextPage,
  });

  @override
  State<HomeParts> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<HomeParts> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => widget.nextPage));
      },

      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          width: 300,
          height: 220,

          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.orange, width: 2),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    widget.imagePath,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const Spacer(), // يوزع المسافة ليبقى النص في الأسفل
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Text(
                    widget.titil,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
