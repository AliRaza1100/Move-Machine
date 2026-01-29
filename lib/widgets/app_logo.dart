import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset("assets/images/new_logo.png", height: 220, width: 220)
        //   return SizedBox(
        //         width: 180,
        //         height: 180,
        //         child: Stack(
        //           alignment: Alignment.center,
        //           children: [
        //             // Updated slot machine with two slots
        //             Container(
        //               width: 160,
        //               height: 160,
        //               decoration: BoxDecoration(
        //                 color: const Color(0xFF2B2D42),
        //                 borderRadius: BorderRadius.circular(16),
        //                 border: Border.all(color: const Color(0xFFFFD166), width: 4),
        //                 boxShadow: [
        //                   BoxShadow(
        //                     color: Colors.black.withOpacity(0.3),
        //                     blurRadius: 10,
        //                     offset: const Offset(0, 5),
        //                   ),
        //                 ],
        //               ),
        //               child: Column(
        //                 mainAxisAlignment: MainAxisAlignment.center,
        //                 children: [
        //                   // "MOVE JACKPOT" text
        //                   Container(
        //                     padding: const EdgeInsets.symmetric(
        //                       horizontal: 8,
        //                       vertical: 4,
        //                     ),
        //                     decoration: BoxDecoration(
        //                       color: const Color(0xFF6A11CB),
        //                       borderRadius: BorderRadius.circular(8),
        //                       border: Border.all(
        //                         color: const Color(0xFFFFD166),
        //                         width: 2,
        //                       ),
        //                     ),
        //                     child: const Text(
        //                       'MOVE JACKPOT',
        //                       style: TextStyle(
        //                         fontFamily: 'Bangers',
        //                         fontSize: 16,
        //                         color: Color(0xFFFFD166),
        //                         letterSpacing: 1,
        //                       ),
        //                     ),
        //                   ),
        //                   const SizedBox(height: 12),
        //                   // Two slots side by side
        //                   Row(
        //                     mainAxisAlignment: MainAxisAlignment.center,
        //                     children: [
        //                       _buildSlot(),
        //                       const SizedBox(width: 8),
        //                       _buildSlot(),
        //                     ],
        //                   ),
        //                   const SizedBox(height: 12),
        //                   // Slot machine handle
        //                   Container(
        //                     width: 20,
        //                     height: 40,
        //                     decoration: BoxDecoration(
        //                       color: const Color(0xFFFF4D6D),
        //                       borderRadius: BorderRadius.circular(10),
        //                       border: Border.all(
        //                         color: const Color(0xFFFFD166),
        //                         width: 2,
        //                       ),
        //                     ),
        //                   ),
        //                 ],
        //               ),
        //             ),
        //           ],
        //         ),
        //       )
        .animate(onPlay: (controller) => controller.repeat())
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.05, 1.05),
          duration: 1.5.seconds,
        )
        .then()
        .scale(
          begin: const Offset(1.05, 1.05),
          end: const Offset(1, 1),
          duration: 1.5.seconds,
        );
    // }

    // Widget _buildSlot() {
    //   return Container(
    //     width: 40,
    //     height: 40,
    //     decoration: BoxDecoration(
    //       color: Colors.white,
    //       borderRadius: BorderRadius.circular(4),
    //       border: Border.all(color: const Color(0xFFFFD166), width: 2),
    //     ),
    //     child: const Center(
    //       child: Text(
    //         '?',
    //         style: TextStyle(
    //           fontFamily: 'Bangers',
    //           fontSize: 24,
    //           color: Color(0xFF2B2D42),
    //         ),
    //       ),
    //     ),
    //   );
  }
}
