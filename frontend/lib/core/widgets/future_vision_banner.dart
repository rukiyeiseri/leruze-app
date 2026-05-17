import 'package:flutter/material.dart';

class FutureVisionBanner extends StatelessWidget {
  const FutureVisionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF005540), Color(0xFF008F64)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Gelecek Vizyonu',
              style: TextStyle(color: Color(0xFF9FF3BE), fontSize: 11),
            ),
            SizedBox(height: 4),
            Text(
              'Bilinçli Tasarruf, Özgür Yarınlar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
