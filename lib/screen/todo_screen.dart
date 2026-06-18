import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_supabase/cubit/todo_cubit.dart';
import 'package:todolist_supabase/model/todo_model.dart';

// 1. Ubah TodoScreen menjadi StatelessWidget untuk mendaftarkan BlocProvider
class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodoCubit(),
      child:
          const TodoView(), // Memuat UI utama di bawah provider
    );
  }
}

// 2. UI utama dipisahkan ke TodoView agar tidak memicu ProviderNotFoundError
class TodoView extends StatefulWidget {
  const TodoView({super.key});

  @override
  State<TodoView> createState() => _TodoViewState();
}

class _TodoViewState extends State<TodoView> {
  // Controller untuk menangkap teks input dari TextField
  final TextEditingController _todoController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // Memicu pengambilan data awal dari Supabase
    context.read<TodoCubit>().fetchTodos();
  }

  @override
  void dispose() {
    _todoController
        .dispose(); // Hapus controller untuk menghindari memory leak
    super.dispose();
  }

  // Helper function untuk mengirim data baru ke Cubit
  void _submitTodo() {
    final text = _todoController.text.trim();
    if (text.isNotEmpty) {
      context.read<TodoCubit>().addTodo(text);
      _todoController
          .clear(); // Bersihkan inputan setelah menambah data
      FocusScope.of(context).unfocus(); // Sembunyikan keyboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _todoController,
                    decoration: const InputDecoration(
                      hintText: 'Tambahkan tugas baru',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) =>
                        _submitTodo(), // Aktif saat tekan enter di keyboard
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed:
                      _submitTodo, // Aktif saat tombol diklik
                  child: const Text('Tambah'),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                // Aktifkan fitur tarik ke bawah untuk refresh data
                await context.read<TodoCubit>().fetchTodos();
              },
              child: BlocBuilder<TodoCubit, List<TodoModel>>(
                builder: (context, state) {
                  final todos = state;

                  if (todos.isEmpty) {
                    // Dibungkus ListView agar RefreshIndicator tetap bisa ditarik walau kosong
                    return ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(
                          child: Text(
                            'Belum ada tugas',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];
                      return ListTile(
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        leading: Checkbox(
                          value: todo.isDone,
                          activeColor: Colors.deepPurple,
                          onChanged: (_) {
                            // Aktifkan perubahan status Checkbox (Selesai / Belum)
                            context
                                .read<TodoCubit>()
                                .toggleTodoStatus(todo);
                          },
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            // Aktifkan fitur hapus data dari database
                            context.read<TodoCubit>().deleteTodo(
                              todo.id,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
