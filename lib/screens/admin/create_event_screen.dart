import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_colors.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() =>
      _CreateEventScreenState();
}

class _CreateEventScreenState
    extends State<CreateEventScreen> {

  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool _isLoading = false;

  // Controllers

  final TextEditingController _title =
  TextEditingController();

  final TextEditingController _description =
  TextEditingController();

  final TextEditingController _venue =
  TextEditingController();

  final TextEditingController _image =
  TextEditingController();

  final TextEditingController _capacity =
  TextEditingController();

  final TextEditingController _fee =
  TextEditingController();

  final TextEditingController _date =
  TextEditingController();

  final TextEditingController _time =
  TextEditingController();

  String _category = "Technology";

  final List<String> _categories = [

    "Technology",

    "Workshop",

    "Seminar",

    "Sports",

    "Competition",

    "Conference",

    "Career Fair",

  ];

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

  // ---------------- DATE PICKER ----------------

  Future<void> _pickDate() async {

    final picked = await showDatePicker(

      context: context,

      initialDate: DateTime.now(),

      firstDate: DateTime.now(),

      lastDate: DateTime(2035),

    );

    if (picked == null) return;

    _date.text =
    "${picked.day}/${picked.month}/${picked.year}";
  }

  // ---------------- TIME PICKER ----------------

  Future<void> _pickTime() async {

    final picked = await showTimePicker(

      context: context,

      initialTime: TimeOfDay.now(),

    );

    if (picked == null) return;

    _time.text = picked.format(context);
  }

  // ---------------- CREATE EVENT ----------------

  Future<void> _createEvent() async {

    if (!_formKey.currentState!.validate()) {

      return;

    }

    setState(() {

      _isLoading = true;

    });

    try {

      await _firestore.collection("events").add({

        "title": _title.text.trim(),

        "description":
        _description.text.trim(),

        "venue": _venue.text.trim(),

        "imageUrl": _image.text.trim(),

        "capacity":
        int.parse(_capacity.text),

        "fee": _fee.text.trim(),

        "date": _date.text,

        "time": _time.text,

        "category": _category,

        "createdAt": Timestamp.now(),

      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          backgroundColor: Colors.green,

          content: Text(
            "Event Created Successfully",
          ),

        ),

      );

      Navigator.pop(context);

    } catch (e) {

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

  // ---------------- BUILD ----------------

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

              // ===== PART 2 STARTS HERE =====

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

              DropdownButtonFormField<String>(
                value: _category,
                decoration: InputDecoration(
                  labelText: "Category",
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: _categories.map((e) {
                  return DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _category = value!;
                  });
                },
              ),

              const SizedBox(height: 18),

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

              Row(
                children: [

                  Expanded(
                    child: TextFormField(
                      controller: _date,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: InputDecoration(
                        labelText: "Date",
                        prefixIcon: const Icon(Icons.calendar_today),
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
                        prefixIcon: const Icon(Icons.access_time),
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
                  return null;
                },
              ),

              const SizedBox(height: 18),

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