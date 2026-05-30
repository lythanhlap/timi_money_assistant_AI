import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CreateTransactionActionSheet {
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Nhap bang anh hoa don'),
                subtitle: const Text('Quet receipt roi AI tach giao dich'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/receipts/scan');
                },
              ),
              ListTile(
                leading: const Icon(Icons.mic_none_rounded),
                title: const Text('Nhap bang giong noi'),
                subtitle: const Text('Noi de AI phan tich giao dich'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/voice/input');
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_note_rounded),
                title: const Text('Nhap bang van ban'),
                subtitle: const Text('Mo form tao giao dich thu cong'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push('/transactions/create');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
