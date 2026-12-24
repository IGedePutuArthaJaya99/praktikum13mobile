import 'package:flutter/material.dart';
import 'firestore_service.dart';
import 'user_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  void _deleteUser(String id) async {
    await _firestoreService.deleteUser(id);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: _firestoreService.getUsers(),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (asyncSnapshot.hasError) {
            return const Center(child: Text("Terjadi Kesalahan"));
          }

          final docs = asyncSnapshot.data?.docs ?? [];

          List<User_model> listUser = docs.map((e) {
            final data = e.data() as Map<String, dynamic>;
            return User_model.fromJson({...data, 'id': e.id});
          }).toList();

          if (listUser.isEmpty) {
            return const Center(child: Text("Belum Ada Data"));
          }

          return ListView.builder(
            itemCount: listUser.length,
            itemBuilder: (context, index) {
              User_model userModel = listUser[index];
              return ListTile(
                title: Text(userModel.title ?? ""),
                subtitle: Text(userModel.description ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _openFormModal(data: userModel),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _openDeleteDialog(userId: userModel.id),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFormModal,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({User_model? data}) {
    if (data != null) {
      _titleController.text = data.title ?? "";
      _descriptionController.text = data.description ?? "";
    } else {
      _titleController.clear();
      _descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          top: 16,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                if (data != null) {
                  data.title = _titleController.text;
                  data.description = _descriptionController.text;
                  await _firestoreService.updateUser(data);
                } else {
                  await _firestoreService.createUser(
                    title: _titleController.text,
                    description: _descriptionController.text,
                  );
                }
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              },
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  void _openDeleteDialog({String? userId}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Hapus data?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Batal"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (userId != null) {
                  _deleteUser(userId);
                }
              },
              child: const Text("Hapus"),
            ),
          ],
        );
      },
    );
  }
}