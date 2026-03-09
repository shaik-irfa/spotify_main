import 'package:flutter/material.dart';

class LoaderScreen extends StatefulWidget {
  const LoaderScreen({super.key});
  @override
  State<LoaderScreen> createState() => _LoaderScreenState();
}

class _LoaderScreenState extends State<LoaderScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 60),
          SizedBox(height: 16),
          Text('Logging you in...', style: TextStyle(color: Colors.white)),
          SizedBox(height: 20),
          CircularProgressIndicator(color: Colors.greenAccent),
        ]),
      ),
    );
  }
}
