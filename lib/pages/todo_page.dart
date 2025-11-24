import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List<String> daftarTugas = [];
  TextEditingController judulController = TextEditingController();
  TextEditingController deskripsiController = TextEditingController();
  DateTime? tanggalDipilih;
  TimeOfDay? jamDipilih;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      daftarTugas = prefs.getStringList('tugas_elegant_v1') ?? [];
    });
  }

  Future<void> simpanData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('tugas_elegant_v1', daftarTugas);
  }

  bool cekStatusSelesai(String dataTugas) {
    List<String> splits = dataTugas.split('##');
    String waktu = (splits.length > 1) ? splits[1] : "";
    String status = (splits.length > 3) ? splits[3] : "0";

    if (status == "1") return true;
    if (waktu.isNotEmpty) {
      try {
        int tahunSekarang = DateTime.now().year;
        DateFormat format = DateFormat('dd MMM • HH:mm');
        DateTime jadwalTugas = format.parse(waktu);
        jadwalTugas = DateTime(tahunSekarang, jadwalTugas.month, jadwalTugas.day, jadwalTugas.hour, jadwalTugas.minute);
        if (DateTime.now().isAfter(jadwalTugas)) return true;
      } catch (e) { return false; }
    }
    return false;
  }

  void toggleStatusSelesai(int index) {
    String mentah = daftarTugas[index];
    List<String> splits = mentah.split('##');
    String judul = splits[0];
    String waktu = splits.length > 1 ? splits[1] : "";
    String deskripsi = splits.length > 2 ? splits[2] : "";
    String statusLama = splits.length > 3 ? splits[3] : "0";
    String statusBaru = (statusLama == "0") ? "1" : "0";
    setState(() { daftarTugas[index] = "$judul##$waktu##$deskripsi##$statusBaru"; });
    simpanData();
  }

  Future<void> pilihJadwal(BuildContext context, Function(DateTime, TimeOfDay) onSelected) async {
    final colorScheme = Theme.of(context).colorScheme;

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            // Ganti warna hitam jadi warna tema Primary
            colorScheme: ColorScheme.light(primary: colorScheme.primary),
            datePickerTheme: DatePickerThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              headerBackgroundColor: colorScheme.primary, // Ikut tema
              headerForegroundColor: colorScheme.onPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // ignore: use_build_context_synchronously
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: ThemeData.light().copyWith(
              colorScheme: ColorScheme.light(
                primary: colorScheme.primary,
                onSurface: colorScheme.onSurface,
              ),
              timePickerTheme: TimePickerThemeData(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                dayPeriodBorderSide: BorderSide(color: colorScheme.primary),
                dialHandColor: colorScheme.primary,
              ),
            ),
            child: child!,
          );
        },
      );
      if (pickedTime != null) onSelected(pickedDate, pickedTime);
    }
  }

  void tampilkanFormTambah() {
    judulController.clear();
    deskripsiController.clear();
    tanggalDipilih = null;
    jamDipilih = null;
    String labelJadwal = "Atur Jadwal";
    
    // AMBIL WARNA TEMA
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface, // Ikut tema
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 25, right: 25, top: 30,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Tugas Baru", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: colorScheme.onSurface)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest, 
                      borderRadius: BorderRadius.circular(20)
                    ),
                    child: TextField(
                      controller: judulController,
                      autofocus: true,
                      decoration: const InputDecoration(hintText: 'Apa yang mau dikerjakan?', border: InputBorder.none),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(color: colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
                    child: TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(hintText: 'Catatan tambahan...', border: InputBorder.none),
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          pilihJadwal(context, (date, time) {
                            setSheetState(() {
                              tanggalDipilih = date;
                              jamDipilih = time;
                              final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                              labelJadwal = DateFormat('dd MMM • HH:mm').format(dt);
                            });
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer, // Warna pudar dari tema
                            borderRadius: BorderRadius.circular(30)
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 18, color: colorScheme.onPrimaryContainer),
                              const SizedBox(width: 8),
                              Text(labelJadwal, style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          tambahTugas();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary, // Ikut warna utama
                          foregroundColor: colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        ),
                        child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void tambahTugas() {
    if (judulController.text.isEmpty) return;
    String judul = judulController.text;
    String deskripsi = deskripsiController.text;
    String waktu = "";
    if (tanggalDipilih != null && jamDipilih != null) {
      final dt = DateTime(tanggalDipilih!.year, tanggalDipilih!.month, tanggalDipilih!.day, jamDipilih!.hour, jamDipilih!.minute);
      waktu = DateFormat('dd MMM • HH:mm').format(dt);
    }
    String dataLengkap = "$judul##$waktu##$deskripsi##0";
    setState(() { daftarTugas.add(dataLengkap); });
    simpanData();
  }

  void hapusTugas(int index) {
    setState(() { daftarTugas.removeAt(index); });
    simpanData();
  }

  void tampilkanDialogEdit(int index) {
    // AMBIL WARNA TEMA
    final colorScheme = Theme.of(context).colorScheme;
    String mentah = daftarTugas[index];
    List<String> splits = mentah.split('##');
    String judulLama = splits[0];
    String waktuLama = splits.length > 1 ? splits[1] : "";
    String deskripsiLama = splits.length > 2 ? splits[2] : "";
    String statusLama = splits.length > 3 ? splits[3] : "0";

    TextEditingController editJudul = TextEditingController(text: judulLama);
    TextEditingController editDeskripsi = TextEditingController(text: deskripsiLama);
    String waktuBaru = waktuLama;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              title: const Text("Edit Tugas", style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: editJudul, decoration: const InputDecoration(labelText: "Judul", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(15))))),
                    const SizedBox(height: 15),
                    TextField(controller: editDeskripsi, decoration: const InputDecoration(labelText: "Deskripsi", border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(15)))), maxLines: 3),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                         Icon(Icons.access_time, size: 20, color: Colors.grey[600]),
                         const SizedBox(width: 10),
                         Text(waktuBaru.isEmpty ? "Tanpa jadwal" : waktuBaru),
                         const Spacer(),
                         TextButton(
                           onPressed: () {
                             pilihJadwal(context, (date, time) {
                               final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                               setDialogState(() { waktuBaru = DateFormat('dd MMM • HH:mm').format(dt); });
                             });
                           },
                           child: Text("Ubah", style: TextStyle(color: colorScheme.primary)),
                         )
                      ],
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(child: const Text("Batal"), onPressed: () => Navigator.pop(context)),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary, 
                    shape: const StadiumBorder()
                  ),
                  child: const Text("Update"),
                  onPressed: () {
                    if (editJudul.text.isNotEmpty) {
                      String hasil = "${editJudul.text}##$waktuBaru##${editDeskripsi.text}##$statusLama";
                      setState(() { daftarTugas[index] = hasil; });
                      simpanData();
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buatKartuTugas(int indexAsli, bool isSelesai) {
    // AMBIL WARNA TEMA
    final colorScheme = Theme.of(context).colorScheme;
    
    String mentah = daftarTugas[indexAsli];
    List<String> splits = mentah.split('##');
    String judul = splits[0];
    String waktu = (splits.length > 1) ? splits[1] : "";
    String deskripsi = (splits.length > 2) ? splits[2] : "";
    String status = (splits.length > 3) ? splits[3] : "0";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isSelesai ? colorScheme.surfaceContainerHighest.withOpacity(0.5) : colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: isSelesai ? [] : [
          BoxShadow(color: colorScheme.shadow.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: ExpansionTile(
          backgroundColor: colorScheme.surface,
          collapsedBackgroundColor: Colors.transparent,
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          leading: GestureDetector(
            onTap: () => toggleStatusSelesai(indexAsli),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28, height: 28,
              decoration: BoxDecoration(
                // WARNA DINAMIS
                color: isSelesai ? Colors.grey.shade300 : colorScheme.primary,
                shape: BoxShape.circle,
                border: isSelesai ? null : Border.all(color: colorScheme.primary, width: 2),
              ),
              child: isSelesai ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
            ),
          ),
          title: Text(judul, style: TextStyle(fontWeight: isSelesai ? FontWeight.normal : FontWeight.bold, fontSize: 16, decoration: isSelesai ? TextDecoration.lineThrough : null, color: isSelesai ? Colors.grey : colorScheme.onSurface)),
          subtitle: waktu.isNotEmpty ? Padding(padding: const EdgeInsets.only(top: 5), child: Row(children: [Icon(Icons.calendar_month_rounded, size: 14, color: (isSelesai && status=="0") ? colorScheme.error : Colors.grey), const SizedBox(width: 5), Text((isSelesai && status == "0") ? "Terlewat! ($waktu)" : waktu, style: TextStyle(fontSize: 12, color: (isSelesai && status == "0") ? colorScheme.error : Colors.grey))])) : null,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Divider(), const SizedBox(height: 5), Text(deskripsi.isNotEmpty ? deskripsi : "Tidak ada catatan.", style: TextStyle(color: Colors.grey[700], height: 1.5)), const SizedBox(height: 15), Row(mainAxisAlignment: MainAxisAlignment.end, children: [TextButton.icon(style: TextButton.styleFrom(foregroundColor: Colors.orange), icon: const Icon(Icons.edit_rounded, size: 18), label: const Text("Edit"), onPressed: () => tampilkanDialogEdit(indexAsli)), TextButton.icon(style: TextButton.styleFrom(foregroundColor: colorScheme.error), icon: const Icon(Icons.delete_rounded, size: 18), label: const Text("Hapus"), onPressed: () => hapusTugas(indexAsli))])]),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // AMBIL WARNA TEMA (PENTING)
    final colorScheme = Theme.of(context).colorScheme;
    
    List<int> indexTugasAktif = [];
    List<int> indexTugasSelesai = [];

    for (int i = 0; i < daftarTugas.length; i++) {
      if (cekStatusSelesai(daftarTugas[i])) indexTugasSelesai.add(i); else indexTugasAktif.add(i);
    }

    return Scaffold(
      backgroundColor: colorScheme.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tampilkanFormTambah,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 5,
        icon: const Icon(Icons.add_rounded, size: 28),
        label: const Text("Tugas Baru", style: TextStyle(fontWeight: FontWeight.bold)),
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
                  Text("Daftar Tugas", style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: colorScheme.onBackground, letterSpacing: -1)),
                ],
              ),
            ),
            Expanded(
              child: daftarTugas.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 100, top: 10),
                      children: [
                        if (indexTugasAktif.isNotEmpty) ...[
                          Padding(padding: const EdgeInsets.only(left: 25, bottom: 10, top: 10), child: Text("PRIORITAS (${indexTugasAktif.length})", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1))),
                          ...indexTugasAktif.map((i) => _buatKartuTugas(i, false)).toList(),
                        ],
                        if (indexTugasSelesai.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(tilePadding: const EdgeInsets.symmetric(horizontal: 25), title: Text("Selesai (${indexTugasSelesai.length})", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)), children: [...indexTugasSelesai.map((i) => _buatKartuTugas(i, true)).toList()])),
                        ]
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: colorScheme.primaryContainer, shape: BoxShape.circle), child: Icon(Icons.auto_awesome_rounded, size: 80, color: colorScheme.onPrimaryContainer)), const SizedBox(height: 20), const Text("Semua Bersih!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 10), Text("mulai tugas baru.", style: TextStyle(color: Colors.grey.shade500))]));
  }
}