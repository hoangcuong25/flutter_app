import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/hike.dart';
import '../../db/db_helper.dart';

class HikeFormScreen extends StatefulWidget {
  final Hike? existing;
  const HikeFormScreen({super.key, this.existing});

  @override
  State<HikeFormScreen> createState() => _HikeFormScreenState();
}

class _HikeFormScreenState extends State<HikeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtl = TextEditingController();
  final _locCtl = TextEditingController();
  final _lengthCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _extra1Ctl = TextEditingController();
  final _extra2Ctl = TextEditingController();

  DateTime? _date;
  bool _parking = false;
  String _difficulty = 'Easy';
  bool _loading = false;

  final DBHelper _db = DBHelper();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _nameCtl.text = e.name;
      _locCtl.text = e.location;
      _lengthCtl.text = e.length;
      _descCtl.text = e.description ?? '';
      _extra1Ctl.text = e.extra1 ?? '';
      _extra2Ctl.text = e.extra2 ?? '';
      _date = DateTime.parse(e.date);
      _parking = e.parking;
      _difficulty = e.difficulty;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  /// Custom validator for Date
  String? _validateDate(_) {
    if (_date == null) return 'Date is required';
    return null;
  }

  /// Validate that Length is a number
  String? _validateLength(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';

    final parsed = double.tryParse(v.trim().split(' ').first);
    if (parsed == null) return 'Length must be a number (e.g. "5" or "5 km")';

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fix the errors above')),
      );
      return;
    }

    _showConfirmation();
  }

  void _showConfirmation() {
    final dateStr = DateFormat('yyyy-MM-dd').format(_date!);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm Hike'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name: ${_nameCtl.text}'),
              Text('Location: ${_locCtl.text}'),
              Text('Date: $dateStr'),
              Text('Parking: ${_parking ? "Yes" : "No"}'),
              Text('Length: ${_lengthCtl.text}'),
              Text('Difficulty: $_difficulty'),
              if (_descCtl.text.isNotEmpty) Text('Description: ${_descCtl.text}'),
              if (_extra1Ctl.text.isNotEmpty) Text('Extra1: ${_extra1Ctl.text}'),
              if (_extra2Ctl.text.isNotEmpty) Text('Extra2: ${_extra2Ctl.text}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Edit'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _loading = true);

              final hike = Hike(
                id: widget.existing?.id,
                name: _nameCtl.text.trim(),
                location: _locCtl.text.trim(),
                date: dateStr,
                parking: _parking,
                length: _lengthCtl.text.trim(),
                difficulty: _difficulty,
                description:
                _descCtl.text.trim().isEmpty ? null : _descCtl.text.trim(),
                extra1:
                _extra1Ctl.text.trim().isEmpty ? null : _extra1Ctl.text.trim(),
                extra2:
                _extra2Ctl.text.trim().isEmpty ? null : _extra2Ctl.text.trim(),
              );

              if (widget.existing == null) {
                await _db.insertHike(hike);
              } else {
                await _db.updateHike(hike);
              }

              setState(() => _loading = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Saved')),
              );
              Navigator.pushReplacementNamed(context, '/hikes');
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Add Hike' : 'Edit Hike')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtl,
                decoration: InputDecoration(labelText: 'Name of hike *'),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _locCtl,
                decoration: InputDecoration(labelText: 'Location *'),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Required' : null,
              ),

              /// Date field using a FormField (correct validation)
              FormField(
                validator: _validateDate,
                builder: (state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _date == null
                                ? 'No date chosen'
                                : DateFormat('yyyy-MM-dd').format(_date!),
                          ),
                        ),
                        TextButton(
                          onPressed: _pickDate,
                          child: Text('Choose Date'),
                        ),
                      ],
                    ),
                    if (state.hasError)
                      Text(state.errorText!,
                          style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),

              SwitchListTile(
                title: Text('Parking available? *'),
                value: _parking,
                onChanged: (v) => setState(() => _parking = v),
              ),

              TextFormField(
                controller: _lengthCtl,
                decoration: InputDecoration(labelText: 'Length (e.g. "5" or "5 km") *'),
                validator: _validateLength,
              ),

              DropdownButtonFormField<String>(
                value: _difficulty,
                items: ['Easy', 'Moderate', 'Hard']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _difficulty = v!),
                decoration: InputDecoration(labelText: 'Difficulty *'),
              ),

              TextFormField(
                controller: _descCtl,
                decoration: InputDecoration(labelText: 'Description (optional)'),
                maxLines: 3,
              ),
              TextFormField(
                controller: _extra1Ctl,
                decoration: InputDecoration(labelText: 'Extra field 1'),
              ),
              TextFormField(
                controller: _extra2Ctl,
                decoration: InputDecoration(labelText: 'Extra field 2'),
              ),

              SizedBox(height: 16),

              _loading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _submit,
                child: Text('Submit & Confirm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
