import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todolist_supabase/model/todo_model.dart';
import 'package:todolist_supabase/service/todo_service.dart'; // Sesuaikan folder service kamu

class TodoCubit extends Cubit<List<TodoModel>> {
  // Panggil TodoService untuk mengurus data database
  final TodoService _todoService = TodoService();

  // Inisialisasi awal dengan data list kosong []
  TodoCubit() : super([]);

  // 1. Fungsi Ambil Data
  Future<void> fetchTodos() async {
    try {
      final todos = await _todoService.fetchTodos();
      emit(todos); // Kirim data baru ke UI
    } catch (e) {
      // Jika error, kamu bisa emit [] atau tangani sesuai kebutuhan
      emit([]);
    }
  }

  // 2. Fungsi Tambah Data
  Future<void> addTodo(String title) async {
    try {
      await _todoService.addTodo(title);
      await fetchTodos(); // Ambil ulang data terbaru setelah berhasil nambah
    } catch (e) {
      // Handle error jika perlu
    }
  }

  // 3. Fungsi Ubah Status Checkbox (Selesai/Belum)
  Future<void> toggleTodoStatus(TodoModel todo) async {
    try {
      // Di service kamu parameternya menerima (id, isDone)
      await _todoService.toggleDone(
        todo.id.toString(),
        todo.isDone,
      );
      await fetchTodos(); // Ambil ulang data terbaru
    } catch (e) {
      // Handle error jika perlu
    }
  }

  // 4. Fungsi Hapus Data
  Future<void> deleteTodo(dynamic id) async {
    try {
      await _todoService.deleteTodo(id.toString());
      await fetchTodos(); // Ambil ulang data terbaru
    } catch (e) {
      // Handle error jika perlu
    }
  }
}
