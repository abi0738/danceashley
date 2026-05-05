import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/class_model.dart';
import '../widgets/custom_widgets.dart';

class ClassManagementView extends StatefulWidget {
  const ClassManagementView({super.key});

  @override
  State<ClassManagementView> createState() => _ClassManagementViewState();
}

class _ClassManagementViewState extends State<ClassManagementView> {
  final _firestoreService = FirestoreService();

  void _showClassDialog([ClassModel? danceClass]) {
    final nameController = TextEditingController(text: danceClass?.nombre ?? '');
    final levelController = TextEditingController(text: danceClass?.nivel ?? '');
    final scheduleController = TextEditingController(text: danceClass?.horario ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(danceClass == null ? 'Nueva Clase' : 'Editar Clase', style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'Nombre de la Clase', controller: nameController),
              const SizedBox(height: 10),
              CustomTextField(label: 'Nivel (E.g. Principiante)', controller: levelController),
              const SizedBox(height: 10),
              CustomTextField(label: 'Horario (E.g. Lun-Mie 18:00)', controller: scheduleController),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            onPressed: () async {
              final newClass = ClassModel(
                id: danceClass?.id ?? '',
                nombre: nameController.text,
                nivel: levelController.text,
                horario: scheduleController.text,
              );

              if (danceClass == null) {
                await _firestoreService.addClass(newClass);
              } else {
                await _firestoreService.updateClass(newClass);
              }
              if (mounted) Navigator.pop(context);
            },
            child: Text(danceClass == null ? 'Crear' : 'Actualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Clases'), backgroundColor: Colors.pinkAccent),
      backgroundColor: Colors.grey[900],
      body: StreamBuilder<List<ClassModel>>(
        stream: _firestoreService.getClasses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay clases registradas', style: TextStyle(color: Colors.white70)));

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final danceClass = snapshot.data![index];
              return Card(
                color: Colors.grey[850],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.pinkAccent, child: Icon(Icons.music_note, color: Colors.white)),
                  title: Text(danceClass.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('Nivel: ${danceClass.nivel} | Horario: ${danceClass.horario}', style: const TextStyle(color: Colors.white70)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: () => _showClassDialog(danceClass)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _firestoreService.deleteClass(danceClass.id)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: () => _showClassDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
