import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> { // Typo fix: _NotePageState
  List<String> daftarCatatan = [];

  @override
  void initState() {
    super.initState();
    muatCatatan();
  }

  Future<void> muatCatatan() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      daftarCatatan = prefs.getStringList('notes_v1') ?? [];
    });
  }

  Future<void> simpanCatatan() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('notes_v1', daftarCatatan);
  }

  void tambahCatatan(String judul, String isi) {
    setState(() {
      // Simpan dengan format Judul##Isi
      daftarCatatan.add("$judul##$isi");
    });
    simpanCatatan();
  }

  void hapusCatatan(int index) {
    setState(() {
      daftarCatatan.removeAt(index);
    });
    simpanCatatan();
  }

  void tampilkanFormInput() {
    TextEditingController judulCtrl = TextEditingController();
    TextEditingController isiCtrl = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 25, right: 25, top: 30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tulis Sesuatu", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: colorScheme.onSurface)),
              const SizedBox(height: 20),
              TextField(
                controller: judulCtrl,
                decoration: InputDecoration(
                  hintText: "Judul Catatan",
                  filled: true, fillColor: colorScheme.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: isiCtrl,
                maxLines: 5, // Kotak lebih tinggi
                decoration: InputDecoration(
                  hintText: "Isi ceritamu di sini...",
                  filled: true, fillColor: colorScheme.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (judulCtrl.text.isNotEmpty || isiCtrl.text.isNotEmpty) {
                      tambahCatatan(judulCtrl.text, isiCtrl.text);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text("Simpan Catatan", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tampilkanFormInput,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.edit, size: 28),
        label: const Text("Catatan Baru", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 30, 25, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text("Catatan", style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: colorScheme.onBackground, letterSpacing: -1)),
                ],
              ),
            ),
            Expanded(
              child: daftarCatatan.isEmpty
                  ? Center(child: Text("Belum ada catatan", style: TextStyle(color: Colors.grey.shade400)))
                  : GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: daftarCatatan.length,
                      itemBuilder: (context, index) {
                        String data = daftarCatatan[index];
                        List<String> pecah = data.split('##');
                        String judul = pecah[0];
                        String isi = pecah.length > 1 ? pecah[1] : "";

                        return GestureDetector(
                          onLongPress: () => hapusCatatan(index), // Tahan untuk hapus
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5))],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(judul, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: Text(isi, maxLines: 6, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600, height: 1.5)),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}