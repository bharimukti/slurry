import 'package:material_ui/material_ui.dart';

class SlurryWordmark extends StatelessWidget {
  const SlurryWordmark({super.key});

  static const headerSize = 27.0;

  @override
  Widget build(BuildContext context) => const Text(
    'slurry.',
    style: TextStyle(
      fontFamily: 'Lora',
      fontSize: headerSize,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.8,
      height: 1,
      color: Color(0xFF302A25),
    ),
  );
}
