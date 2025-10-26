import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../services/storage_service.dart';
import 'media_page.dart'; // pastikan file media_page.dart ada di folder 'pages'

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _sortOption = 'Tanggal Terdekat';

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedCategoryAdd;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await StorageService.loadEvents();
    setState(() {
      _events = events;
      _filteredEvents = List.from(events);
    });
  }

  Future<void> _saveEvents() async {
    await StorageService.saveEvents(_events);
  }

  void _filterEvents() {
    List<Event> temp = List.from(_events);

    if (_searchQuery.isNotEmpty) {
      temp = temp
          .where((e) =>
      e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_selectedCategory != 'Semua') {
      temp = temp.where((e) => e.category == _selectedCategory).toList();
    }

    if (_sortOption == 'Tanggal Terdekat') {
      temp.sort((a, b) => a.date.compareTo(b.date));
    } else {
      temp.sort((a, b) => b.date.compareTo(a.date));
    }

    setState(() => _filteredEvents = temp);
  }

  void _addEvent() {
    if (_titleController.text.isEmpty ||
        _selectedCategoryAdd == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data event!')),
      );
      return;
    }

    final newEvent = Event(
      title: _titleController.text,
      category: _selectedCategoryAdd!,
      date: _selectedDate!,
      time: _selectedTime!.format(context),
      location: _locationController.text,
      notes: _notesController.text,
    );

    setState(() {
      _events.add(newEvent);
    });
    _saveEvents();
    _filterEvents();

    _titleController.clear();
    _locationController.clear();
    _notesController.clear();
    _selectedCategoryAdd = null;
    _selectedDate = null;
    _selectedTime = null;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Event ditambahkan!')));
  }

  void _toggleEventStatus(Event event) {
    setState(() {
      event.isDone = !event.isDone;
    });
    _saveEvents();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Event Planner'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.event), text: 'Daftar Event'),
              Tab(icon: Icon(Icons.add), text: 'Tambah Event'),
              Tab(icon: Icon(Icons.perm_media), text: 'Media'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildEventList(),
            _buildAddEventForm(),
            const MediaPage(), // ✅ MediaPage dipanggil di sini
          ],
        ),
      ),
    );
  }

  Widget _buildEventList() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Cari Event...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
              _filterEvents();
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DropdownButton<String>(
                value: _selectedCategory,
                items: [
                  'Semua',
                  'Seminar',
                  'Ulang Tahun',
                  'Acara Kampus',
                  'Acara Kantor',
                  'Acara Keluarga',
                  'Lainnya'
                ]
                    .map(
                      (cat) =>
                      DropdownMenuItem(value: cat, child: Text(cat)),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                  _filterEvents();
                },
              ),
              DropdownButton<String>(
                value: _sortOption,
                items: ['Tanggal Terdekat', 'Tanggal Terjauh']
                    .map(
                      (opt) =>
                      DropdownMenuItem(value: opt, child: Text(opt)),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() => _sortOption = value!);
                  _filterEvents();
                },
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: _filteredEvents.isEmpty
                ? const Center(child: Text('Belum ada event.'))
                : ListView.builder(
              itemCount: _filteredEvents.length,
              itemBuilder: (context, index) {
                final event = _filteredEvents[index];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Card(
                    key: ValueKey(event.title),
                    child: ListTile(
                      title: Text(event.title),
                      subtitle: Text(
                          "${event.category} • ${DateFormat('dd MMM yyyy').format(event.date)} (${event.time})"),
                      trailing: IconButton(
                        icon: Icon(
                          event.isDone
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: event.isDone
                              ? Colors.green
                              : Colors.orange,
                        ),
                        onPressed: () => _toggleEventStatus(event),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddEventForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Judul Event'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedCategoryAdd,
            items: [
              'Seminar',
              'Ulang Tahun',
              'Acara Kampus',
              'Acara Kantor',
              'Acara Keluarga',
              'Lainnya'
            ]
                .map((cat) =>
                DropdownMenuItem(value: cat, child: Text(cat)))
                .toList(),
            onChanged: (value) => setState(() => _selectedCategoryAdd = value),
            decoration:
            const InputDecoration(labelText: 'Kategori Event'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(_selectedDate == null
                    ? 'Belum pilih tanggal'
                    : DateFormat('dd MMM yyyy').format(_selectedDate!)),
              ),
              ElevatedButton(
                  onPressed: _pickDate, child: const Text('Pilih Tanggal')),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(_selectedTime == null
                    ? 'Belum pilih waktu'
                    : _selectedTime!.format(context)),
              ),
              ElevatedButton(
                  onPressed: _pickTime, child: const Text('Pilih Waktu')),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(labelText: 'Lokasi Acara'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            decoration:
            const InputDecoration(labelText: 'Catatan (opsional)'),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _addEvent,
            icon: const Icon(Icons.save),
            label: const Text('Simpan Event'),
          ),
        ],
      ),
    );
  }
}
