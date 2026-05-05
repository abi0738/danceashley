import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import '../widgets/custom_widgets.dart';

class UserManagementView extends StatefulWidget {
  const UserManagementView({super.key});

  @override
  State<UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<UserManagementView> {
  final _firestoreService = FirestoreService();

  void _showUserDialog([UserModel? user]) {
    final nameController = TextEditingController(text: user?.nombre ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final rolController = TextEditingController(text: user?.rol ?? 'usuario');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(user == null ? 'Nuevo Usuario' : 'Editar Usuario', style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'Nombre', controller: nameController),
              const SizedBox(height: 10),
              CustomTextField(label: 'Email', controller: emailController),
              const SizedBox(height: 10),
              CustomTextField(label: 'Rol', controller: rolController),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
            onPressed: () async {
              final newUser = UserModel(
                uid: user?.uid ?? DateTime.now().millisecondsSinceEpoch.toString(),
                nombre: nameController.text,
                email: emailController.text,
                rol: rolController.text,
              );

              if (user == null) {
                await _firestoreService.saveUser(newUser);
              } else {
                await _firestoreService.updateUser(newUser);
              }
              if (mounted) Navigator.pop(context);
            },
            child: Text(user == null ? 'Crear' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Usuarios'), backgroundColor: Colors.purpleAccent),
      backgroundColor: Colors.grey[900],
      body: StreamBuilder<List<UserModel>>(
        stream: _firestoreService.getUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay usuarios', style: TextStyle(color: Colors.white70)));

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final user = snapshot.data![index];
              return Card(
                color: Colors.grey[850],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.purpleAccent, child: Text(user.nombre[0].toUpperCase())),
                  title: Text(user.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('${user.email} - Rol: ${user.rol}', style: const TextStyle(color: Colors.white70)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: () => _showUserDialog(user)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _firestoreService.deleteUser(user.uid)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purpleAccent,
        onPressed: () => _showUserDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
