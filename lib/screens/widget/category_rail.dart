// // screens/widget/category_rail.dart
// //
// // Replaces the three flat skewed slabs on the right of the Projects section.
// // A vertical "index" of the three disciplines: big type, a glowing marker that
// // glides to the active entry, a short description and a project count.

// import 'package:flutter/material.dart';

// import '../../utils/color.dart';
// import 'premium_project_card.dart' show ProjectData;

// class CategoryRail extends StatefulWidget {
//   final int selected;
//   final ValueChanged<int> onSelect;
//   const CategoryRail({
//     super.key,
//     required this.selected,
//     required this.onSelect,
//   });

//   @override
//   State<CategoryRail> createState() => _CategoryRailState();
// }

// class _CategoryRailState extends State<CategoryRail> {
//   static const double _itemH = 126;
//   static const double _w = 380;
//   static const List<String> _titles = ['UI / UX', 'DEVELOPED', 'IOT'];
//   static const List<String> _notes = [
//     'Interfaces, flows and prototypes',
//     'Full-stack apps and portals',
//     'Sensors, boards and smart devices',
//   ];

//   int _hover = -1;

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: _w,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(width: 34, height: 2, color: AppColors.orange),
//               const SizedBox(width: 12),
//               const Text(
//                 'Pick a discipline',
//                 style: TextStyle(
//                   fontFamily: 'League Spartan',
//                   fontWeight: FontWeight.w700,
//                   fontSize: 15,
//                   letterSpacing: 1,
//                   color: AppColors.white70,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 22),
//           SizedBox(
//             height: _itemH * 3,
//             child: Stack(
//               children: [
//                 // track
//                 Positioned(
//                   left: 0,
//                   top: 0,
//                   bottom: 0,
//                   width: 1,
//                   child: ColoredBox(color: AppColors.white.withOpacity(0.14)),
//                 ),
//                 // glowing marker that glides to the active entry
//                 AnimatedPositioned(
//                   duration: const Duration(milliseconds: 500),
//                   curve: Curves.easeInOutCubic,
//                   left: -2,
//                   top: widget.selected * _itemH + 16,
//                   height: _itemH - 32,
//                   width: 5,
//                   child: DecoratedBox(
//                     decoration: BoxDecoration(
//                       color: AppColors.orange,
//                       borderRadius: BorderRadius.circular(3),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColors.orange.withOpacity(0.7),
//                           blurRadius: 18,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Column(children: [for (int i = 0; i < 3; i++) _item(i)]),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               Icon(
//                 Icons.touch_app_outlined,
//                 size: 16,
//                 color: AppColors.white.withOpacity(0.45),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Tap any card in the ring to open it',
//                 style: TextStyle(
//                   fontFamily: 'League Spartan',
//                   fontSize: 13,
//                   color: AppColors.white.withOpacity(0.45),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _item(int i) {
//     final bool sel = i == widget.selected;
//     final bool hov = _hover == i;
//     final Color titleColor = sel
//         ? AppColors.white
//         : (hov ? AppColors.orange : AppColors.white.withOpacity(0.30));

//     return MouseRegion(
//       cursor: SystemMouseCursors.click,
//       onEnter: (_) => setState(() => _hover = i),
//       onExit: (_) => setState(() {
//         if (_hover == i) _hover = -1;
//       }),
//       child: GestureDetector(
//         behavior: HitTestBehavior.opaque,
//         onTap: () => widget.onSelect(i),
//         child: SizedBox(
//           height: _itemH,
//           child: AnimatedPadding(
//             duration: const Duration(milliseconds: 350),
//             curve: Curves.easeOutCubic,
//             padding: EdgeInsets.only(left: sel ? 34 : (hov ? 40 : 28)),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             '0${i + 1}',
//                             style: TextStyle(
//                               fontFamily: 'League Spartan',
//                               fontWeight: FontWeight.w800,
//                               fontSize: 13,
//                               letterSpacing: 2,
//                               color: sel
//                                   ? AppColors.orange
//                                   : AppColors.white.withOpacity(0.4),
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Text(
//                             '${ProjectData.projectCount} projects',
//                             style: TextStyle(
//                               fontFamily: 'League Spartan',
//                               fontSize: 13,
//                               color: AppColors.white.withOpacity(
//                                 sel ? 0.6 : 0.3,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       FittedBox(
//                         fit: BoxFit.scaleDown,
//                         alignment: Alignment.centerLeft,
//                         child: AnimatedDefaultTextStyle(
//                           duration: const Duration(milliseconds: 300),
//                           style: TextStyle(
//                             fontFamily: 'selznick',
//                             fontSize: sel ? 46 : 38,
//                             letterSpacing: 3,
//                             height: 1.05,
//                             color: titleColor,
//                           ),
//                           child: Text(_titles[i]),
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       AnimatedOpacity(
//                         duration: const Duration(milliseconds: 300),
//                         opacity: sel ? 1 : 0,
//                         child: Text(
//                           _notes[i],
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: TextStyle(
//                             fontFamily: 'League Spartan',
//                             fontSize: 15,
//                             color: AppColors.white.withOpacity(0.72),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 AnimatedContainer(
//                   duration: const Duration(milliseconds: 300),
//                   width: 44,
//                   height: 44,
//                   margin: const EdgeInsets.only(right: 4),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: sel
//                         ? AppColors.orange
//                         : (hov
//                               ? AppColors.white.withOpacity(0.10)
//                               : AppColors.transparent),
//                     border: Border.all(
//                       color: sel ? AppColors.orange : AppColors.white24,
//                     ),
//                     boxShadow: sel
//                         ? [
//                             BoxShadow(
//                               color: AppColors.orange.withOpacity(0.5),
//                               blurRadius: 20,
//                             ),
//                           ]
//                         : [],
//                   ),
//                   child: AnimatedRotation(
//                     turns: sel ? 0 : -0.125,
//                     duration: const Duration(milliseconds: 300),
//                     child: const Icon(
//                       Icons.arrow_forward_rounded,
//                       size: 20,
//                       color: AppColors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }