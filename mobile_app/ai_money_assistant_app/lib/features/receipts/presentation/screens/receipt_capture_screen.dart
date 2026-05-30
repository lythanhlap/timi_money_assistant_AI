import 'package:flutter/material.dart';

class ReceiptCaptureScreen extends StatelessWidget {
  const ReceiptCaptureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhập bằng ảnh hóa đơn'),
        
      ),
      body: const Center(
        child: Text('Receipt capture screen'),
      ),
    );
  }
}