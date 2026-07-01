import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugas Interaksi Data',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TodoListScreen(),
    );
  }
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  // Fungsi untuk mengambil data (HTTP GET)
  Future<List<dynamic>> fetchTodos() async {
    var url = Uri.parse('https://jsonplaceholder.typicode.com/todos/');
    var response = await http.get(url);

    if (response.statusCode == 200) {
      // Proses data jika berhasil
      return json.decode(response.body);
    } else {
      // Error handling jika permintaan gagal
      throw Exception('Permintaan gagal dengan kode status: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas (Todos)'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchTodos(),
        builder: (context, snapshot) {
          // Menampilkan loading indikator saat data sedang diambil
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          // Menampilkan pesan error jika gagal
          else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } 
          // Menampilkan data jika berhasil
          else if (snapshot.hasData) {
            var todos = snapshot.data!;
            return ListView.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                var todo = todos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: todo['completed'] ? Colors.green : Colors.red,
                      child: Icon(
                        todo['completed'] ? Icons.check : Icons.close,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      todo['title'],
                      style: TextStyle(
                        decoration: todo['completed'] 
                            ? TextDecoration.lineThrough 
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text('ID: ${todo['id']} | User ID: ${todo['userId']}'),
                  ),
                );
              },
            );
          }
          // Tampilan default jika kosong
          return const Center(child: Text('Tidak ada data.'));
        },
      ),
    );
  }
}