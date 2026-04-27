import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      home: ListUserDataPage(),
      debugShowCheckedModeBanner: false,
    ),
  );
}

class ListUserDataPage extends StatefulWidget {
  const ListUserDataPage({super.key});

  @override
  State<ListUserDataPage> createState() => _ListUserDataPageState();
}

class _ListUserDataPageState extends State<ListUserDataPage> {
  // 1. Data list statis awal menggunakan model
  List<UserModel> userlist = [
    UserModel(id: 1, nama: "User 1", umur: 19),
    UserModel(id: 2, nama: "User 2", umur: 20),
  ];

  // 2. Controller untuk menangkap input teks
  final nameController = TextEditingController();
  final umurController = TextEditingController();

  // 3. Fungsi Form (Muncul sebagai Bottom Sheet)
  void form(int? id) {
    if (id != null) {
      // Jika mode Edit: Isi field dengan data yang sudah ada
      final user = userlist.firstWhere((element) => element.id == id);
      nameController.text = user.nama;
      umurController.text = user.umur.toString();
    } else {
      // Jika mode Tambah: Kosongkan input
      nameController.clear();
      umurController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Supaya form naik saat keyboard muncul
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          // Menambahkan padding bawah agar tidak tertutup keyboard
          bottom: MediaQuery.of(context).viewInsets.bottom + 50,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: "nama"),
            ),
            TextField(
              controller: umurController,
              decoration: const InputDecoration(hintText: "umur"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => save(id),
              child: Text(id == null ? "tambah" : "perbaharui"),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Fungsi Save (Untuk Tambah dan Update)
  void save(int? id) {
    setState(() {
      if (id == null) {
        // Logika Tambah Data Baru
        int nextID = userlist.isEmpty ? 1 : userlist.last.id! + 1;
        userlist.add(
          UserModel(
            id: nextID,
            nama: nameController.text,
            umur: int.parse(umurController.text),
          ),
        );
      } else {
        // Logika Update Data yang Sudah Ada
        final user = userlist.firstWhere((element) => element.id == id);
        user.nama = nameController.text;
        user.umur = int.parse(umurController.text);
      }
    });
    Navigator.pop(context); // Menutup form setelah simpan
  }

  // 5. Fungsi Delete (Menampilkan Dialog Konfirmasi)
  void delete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("konfirmasi hapus"),
        content: const Text("apakah Anda yakin ingin menghapus data ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("batal"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                userlist.removeWhere((element) => element.id == id);
              });
              Navigator.pop(context); // Menutup dialog setelah hapus
            },
            child: const Text("hapus"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("user list"),
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        itemCount: userlist.length,
        itemBuilder: (context, i) {
          final user = userlist[i];
          return ListTile(
            title: Text(user.nama),
            subtitle: Text("${user.umur} tahun"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => form(user.id),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => delete(user.id!),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => form(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// 6. Class Model (Ditaruh satu file agar simpel)
class UserModel {
  int? id;
  String nama;
  int umur;

  UserModel({this.id, required this.nama, required this.umur});
}
