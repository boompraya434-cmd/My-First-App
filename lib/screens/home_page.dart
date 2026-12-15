import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.fullname});

  final String fullname;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFACFFEC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.waving_hand_outlined,
              size: 72,
              color: Color(0xFF3582D9),
            ),
            const SizedBox(height: 20),
            const Text(
              'ยินดีต้อนรับ',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(fullname, style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
