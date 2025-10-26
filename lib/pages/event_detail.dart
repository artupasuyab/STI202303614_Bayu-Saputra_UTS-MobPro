import 'package:flutter/material.dart';
import '../models/event_model.dart';

class EventDetailPage extends StatefulWidget {
  final Event event;
  final Function(Event)? onUpdate;
  final Function(Event)? onDelete;

  const EventDetailPage({
    super.key,
    required this.event,
    this.onUpdate,
    this.onDelete,
  });

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  late Event currentEvent;
  bool isEditing = false;

  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentEvent = widget.event;
  }

  @override
  Widget build(BuildContext context) {
    if (isEditing) {
      _titleController.text = currentEvent.title;
      _categoryController.text = currentEvent.category;
      _locationController.text = currentEvent.location;
      _notesController.text = currentEvent.notes;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Acara'),
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit),
            onPressed: () => setState(() => isEditing = !isEditing),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              widget.onDelete?.call(currentEvent);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isEditing ? _buildEditForm() : _buildDetailView(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            currentEvent.isDone = !currentEvent.isDone;
          });
          widget.onUpdate?.call(currentEvent);
        },
        backgroundColor: currentEvent.isDone ? Colors.green : Colors.orange,
        child: Icon(
          currentEvent.isDone ? Icons.check : Icons.timelapse,
        ),
      ),
    );
  }

  /// 🧭 Tampilan Detail Event
  Widget _buildDetailView() {
    final now = DateTime.now();
    final eventDate = currentEvent.date;
    String status;

    if (currentEvent.isDone) {
      status = "Selesai";
    } else if (eventDate.isBefore(now)) {
      status = "Sudah Berlalu";
    } else if (_isSameDay(eventDate, now)) {
      status = "Hari Ini";
    } else {
      status = "Akan Datang";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currentEvent.title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Kategori: ${currentEvent.category}'),
        Text('Tanggal: ${currentEvent.date.toLocal()}'),
        Text('Waktu: ${currentEvent.time}'),
        Text('Lokasi: ${currentEvent.location}'),
        const SizedBox(height: 12),
        if (currentEvent.notes.isNotEmpty)
          Text('Catatan: ${currentEvent.notes}'),
        const SizedBox(height: 12),
        Text(
          'Status: $status',
          style: TextStyle(
            color: status == "Selesai"
                ? Colors.green
                : status == "Hari Ini"
                ? Colors.orange
                : Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// ✏️ Form Edit Event
  Widget _buildEditForm() {
    return ListView(
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Judul'),
        ),
        TextField(
          controller: _categoryController,
          decoration: const InputDecoration(labelText: 'Kategori'),
        ),
        TextField(
          controller: _locationController,
          decoration: const InputDecoration(labelText: 'Lokasi'),
        ),
        TextField(
          controller: _notesController,
          decoration: const InputDecoration(labelText: 'Catatan'),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            setState(() {
              currentEvent.title = _titleController.text;
              currentEvent.category = _categoryController.text;
              currentEvent.location = _locationController.text;
              currentEvent.notes = _notesController.text;
              isEditing = false;
            });
            widget.onUpdate?.call(currentEvent);
          },
          child: const Text('Simpan Perubahan'),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
