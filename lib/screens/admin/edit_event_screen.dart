import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../constants/event_categories.dart';
import '../../../utils/app_colors.dart';

class EditEventScreen extends StatefulWidget {
  final DocumentSnapshot event;

  const EditEventScreen({
    super.key,
    required this.event,
  });

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _loading = false;

  late TextEditingController _title;
  late TextEditingController _description;
  late TextEditingController _venue;
  late TextEditingController _image;
  late TextEditingController _capacity;
  late TextEditingController _fee;
  late TextEditingController _date;
  late TextEditingController _time;

  List<String> _selectedTags = [];

  late String _category;
  late String _status;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  final List<String> _categories = [
    ...EventCategories.categories,
  ];

  final List<String> _statuses = [
    'published',
    'draft',
  ];

  @override
  void initState() {
    super.initState();

    final data = widget.event.data() as Map<String, dynamic>;

    final rawStartAt = data['startAt'];
    DateTime? savedStartAt;

    if (rawStartAt is Timestamp) {
      savedStartAt = rawStartAt.toDate();
    } else if (rawStartAt is DateTime) {
      savedStartAt = rawStartAt;
    }

    final savedDate = data['date']?.toString() ?? '';
    final savedTime = data['time']?.toString() ?? '';

    final parsedDateTime = _parseDateAndTime(savedDate, savedTime);
    final initialDateTime = savedStartAt ?? parsedDateTime;

    _selectedDate = initialDateTime ?? DateTime.now();
    _selectedTime = initialDateTime != null
        ? TimeOfDay.fromDateTime(initialDateTime)
        : TimeOfDay.now();

    _title = TextEditingController(
      text: data['title']?.toString() ?? '',
    );

    _description = TextEditingController(
      text: data['description']?.toString() ?? '',
    );

    _venue = TextEditingController(
      text: data['venue']?.toString() ?? '',
    );

    _image = TextEditingController(
      text: data['imageUrl']?.toString() ?? '',
    );

    _capacity = TextEditingController(
      text: (data['capacity'] ?? 200).toString(),
    );

    _fee = TextEditingController(
      text: data['fee']?.toString() ?? 'FREE',
    );

    _date = TextEditingController(text: savedDate);
    _time = TextEditingController(text: savedTime);

    _category = data['category']?.toString() ?? 'Technology';

    // Preserve older categories.
    if (!_categories.contains(_category)) {
      _categories.add(_category);
    }

    // Load existing event tags.
    final rawTags = data['tags'];

    if (rawTags is List) {
      final savedTags = rawTags.whereType<String>().toList();

      final availableTags =
      EventCategories.getTagsForCategory(_category);

      _selectedTags = savedTags.map((savedTag) {
        // Match old lowercase tags with predefined tags.
        final matchingTag = availableTags.where(
              (tag) => tag.toLowerCase() == savedTag.toLowerCase(),
        );

        return matchingTag.isNotEmpty ? matchingTag.first : savedTag;
      }).toList();
    }

    _status = data['status'] == 'draft' ? 'draft' : 'published';
  }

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

  DateTime? _parseDateAndTime(String date, String time) {
    try {
      final dateParts = date.split('/');
      if (dateParts.length != 3) return null;

      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);

      final timeParts = time.trim().split(RegExp(r'\s+'));
      if (timeParts.isEmpty) return null;

      final clockParts = timeParts[0].split(':');
      if (clockParts.length != 2) return null;

      int hour = int.parse(clockParts[0]);
      final minute = int.parse(clockParts[1]);

      if (timeParts.length > 1) {
        final period = timeParts[1].toUpperCase();

        if (period == 'PM' && hour < 12) {
          hour += 12;
        } else if (period == 'AM' && hour == 12) {
          hour = 0;
        }
      }

      return DateTime(year, month, day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
      _date.text = '${picked.day}/${picked.month}/${picked.year}';
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (picked == null) return;

    setState(() {
      _selectedTime = picked;
      _time.text = picked.format(context);
    });
  }

  List<String> _getTags() {
    return _selectedTags.toSet().toList();
  }

  DateTime _getStartAt() {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
  }

  Future<void> _updateEvent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final startAt = _getStartAt();

      await _firestore
          .collection('events')
          .doc(widget.event.id)
          .update({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'venue': _venue.text.trim(),
        'imageUrl': _image.text.trim(),
        'capacity': int.parse(_capacity.text.trim()),
        'fee': _fee.text.trim(),
        'date': _date.text,
        'time': _time.text,
        'category': _category,

        // Recommendation system fields
        'tags': _getTags(),
        'status': _status,
        'startAt': Timestamp.fromDate(startAt),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Event Updated Successfully'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Failed to update event: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      appBar: AppBar(
        title: const Text(
          'Edit Event',
          style: TextStyle(fontWeight: FontWeight.bold),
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
              TextFormField(
                controller: _title,
                decoration: InputDecoration(
                  labelText: 'Event Title',
                  prefixIcon: const Icon(Icons.event),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter event title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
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
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Category',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _category = value;

                    // Keep only tags available in the newly selected category.
                    final availableTags =
                    EventCategories.getTagsForCategory(value);

                    _selectedTags = _selectedTags
                        .where((tag) => availableTags.contains(tag))
                        .toList();
                  });
                },
              ),

              const SizedBox(height: 18),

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
                    children: [
                      ...{
                        ...EventCategories.getTagsForCategory(_category),
                        ..._selectedTags,
                      }.map((tag) {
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
                      }),
                    ],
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

              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: 'Event Status',
                  prefixIcon: const Icon(Icons.visibility),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: _statuses.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(
                      status == 'published' ? 'Published' : 'Draft',
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _status = value;
                  });
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _venue,
                decoration: InputDecoration(
                  labelText: 'Venue',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter venue';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _date,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: 'Date',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Select date';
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
                        labelText: 'Time',
                        prefixIcon: const Icon(Icons.access_time),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Select time';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _capacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Capacity',
                  prefixIcon: const Icon(Icons.people),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  final capacity = int.tryParse(value?.trim() ?? '');

                  if (capacity == null || capacity <= 0) {
                    return 'Enter a valid capacity';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _fee,
                decoration: InputDecoration(
                  labelText: 'Fee',
                  hintText: 'FREE or 1000 PKR',
                  prefixIcon: const Icon(Icons.payments),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter fee';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _image,
                decoration: InputDecoration(
                  labelText: 'Image URL',
                  prefixIcon: const Icon(Icons.image),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter image URL';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _updateEvent,
                  icon: _loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    _loading ? 'Updating Event...' : 'Update Event',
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