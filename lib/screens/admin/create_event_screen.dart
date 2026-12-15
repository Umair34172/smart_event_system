import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../constants/event_categories.dart';
import '../../../utils/app_colors.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() =>
      _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool _isLoading = false;

  // Controllers
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _venue = TextEditingController();
  final TextEditingController _image = TextEditingController();
  final TextEditingController _capacity = TextEditingController();
  final TextEditingController _fee = TextEditingController();
  final TextEditingController _date = TextEditingController();
  final TextEditingController _time = TextEditingController();

  // Selected tags (replaces free-text tags field)
  List<String> _selectedTags = [];

  String _category = EventCategories.categories.first;

  // New event status
  String _status = 'published';

  // Preserve selected date and time for startAt
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _venue.dispose();
    _image.dispose();
    _capacity.dispose();
    _fee.dispose();
    _date.dispose();
    _time.dispose();

    super.dispose();
  }

  // DATE PICKER
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
      _date.text =
      "${picked.day}/${picked.month}/${picked.year}";
    });
  }

  // TIME PICKER
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (picked == null) return;

    setState(() {
      _selectedTime = picked;
      _time.text = picked.format(context);
    });
  }

  // CONVERT SELECTED DATE AND TIME INTO DATETIME
  DateTime _getStartAt() {
    final date = _selectedDate!;
    final time = _selectedTime!;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  // CREATE EVENT
  Future<void> _createEvent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select event date and time'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final startAt = _getStartAt();

      await _firestore.collection("events").add({
        "title": _title.text.trim(),
        "description": _description.text.trim(),
        "venue": _venue.text.trim(),
        "imageUrl": _image.text.trim(),
        "capacity": int.parse(_capacity.text),
        "fee": _fee.text.trim(),
        "date": _date.text,
        "time": _time.text,
        "category": _category,
        "createdAt": Timestamp.now(),

        // New AI recommendation fields
        "tags": _selectedTags,
        "status": _status,
        "startAt": Timestamp.fromDate(startAt),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Event Created Successfully"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      appBar: AppBar(
        title: const Text(
          "Create Event",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // EVENT TITLE
              TextFormField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: "Event Title",
                  prefixIcon: const Icon(Icons.event),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter event title";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // DESCRIPTION
              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: "Description",
                  alignLabelWithHint: true,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 70),
                    child: Icon(Icons.description),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter description";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // CATEGORY
              DropdownButtonFormField<String>(
                value: _category,
                decoration: InputDecoration(
                  labelText: "Category",
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: EventCategories.categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _category = value;
                      _selectedTags.clear();
                    });
                  }
                },
              ),

              const SizedBox(height: 18),

              // EVENT TAGS (selectable)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Event Tags',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Select one or more tags related to your event.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: EventCategories
                        .getTagsForCategory(_category)
                        .map((tag) {
                      final isSelected = _selectedTags.contains(tag);

                      return FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Selected: ${_selectedTags.length}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // EVENT STATUS
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  labelText: "Event Status",
                  prefixIcon: const Icon(Icons.publish),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'published',
                    child: Text("Published"),
                  ),
                  DropdownMenuItem(
                    value: 'draft',
                    child: Text("Draft"),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 18),

              // VENUE
              TextFormField(
                controller: _venue,
                decoration: InputDecoration(
                  labelText: "Venue",
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter venue";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // DATE AND TIME
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _date,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: "Date",
                        prefixIcon:
                        const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Select date";
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: TextFormField(
                      controller: _time,
                      readOnly: true,
                      onTap: _pickTime,
                      decoration: InputDecoration(
                        labelText: "Time",
                        prefixIcon:
                        const Icon(Icons.access_time),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Select time";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // CAPACITY
              TextFormField(
                controller: _capacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Capacity",
                  prefixIcon: const Icon(Icons.people),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter capacity";
                  }

                  if (int.tryParse(value) == null ||
                      int.parse(value) <= 0) {
                    return "Enter a valid capacity";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              // FEE
              TextFormField(
                controller: _fee,
                decoration: InputDecoration(
                  labelText: "Fee",
                  hintText: "FREE or 1000 PKR",
                  prefixIcon: const Icon(Icons.payments),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter fee";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // IMAGE URL
              TextFormField(
                controller: _image,
                decoration: InputDecoration(
                  labelText: "Image URL",
                  prefixIcon: const Icon(Icons.image),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter image URL";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              // CREATE BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _createEvent,

                  icon: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.add),

                  label: Text(
                    _isLoading
                        ? "Creating Event..."
                        : "Create Event",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}