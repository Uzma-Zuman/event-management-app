import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddEventScreen extends StatefulWidget {
  final Map<String, String>? event; // existing event data for editing

  const AddEventScreen({super.key, this.event});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen>
    with SingleTickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    // Pre-fill fields if editing
    if (widget.event != null) {
      _titleController.text = widget.event!['title'] ?? '';
      _locationController.text = widget.event!['location'] ?? '';
      _descriptionController.text = widget.event!['description'] ?? '';
      if (widget.event!['date'] != null && widget.event!['date']!.isNotEmpty) {
        _selectedDate = DateFormat('dd MMM yyyy').parse(widget.event!['date']!);
      }
      if (widget.event!['time'] != null && widget.event!['time']!.isNotEmpty) {
        _selectedTime = _parseTime(widget.event!['time']!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String timeString) {
    try {
      // Clean the string just in case it has extra spaces or unexpected chars
      final cleaned = timeString.trim().split(' ').take(2).join(' '); // "10:57 PM"
      final dateTime = DateFormat.jm().parse(cleaned);
      return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
    } catch (e) {
      // If parsing fails, return current time
      return TimeOfDay.now();
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.primaryColor,
              onPrimary: Colors.white,
              surface: theme.cardColor,
              onSurface: theme.textTheme.bodyMedium?.color,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: theme.primaryColor),
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: theme.scaffoldBackgroundColor,
              dayPeriodTextColor: theme.primaryColor,
              hourMinuteTextColor: MaterialStateColor.resolveWith(
                      (states) => theme.textTheme.bodyLarge!.color!),
            ),
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  void _saveEvent() {
    if (_titleController.text.isEmpty ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    Navigator.pop(context, {
      'title': _titleController.text,
      'date': DateFormat('dd MMM yyyy').format(_selectedDate!),
      'time': _selectedTime!.format(context),
      'location': _locationController.text,
      'description': _descriptionController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.event == null ? "Add Event" : "Edit Event"),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle("Event Details", theme),
              _inputField(_titleController, "Event title", Icons.event, theme),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _pickerTile(
                      "Date",
                      _selectedDate == null
                          ? "Select date"
                          : DateFormat('dd MMM yyyy').format(_selectedDate!),
                      Icons.calendar_today,
                      _pickDate,
                      theme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _pickerTile(
                      "Time",
                      _selectedTime == null
                          ? "Select time"
                          : _selectedTime!.format(context),
                      Icons.access_time,
                      _pickTime,
                      theme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _inputField(_locationController, "Location (optional)", Icons.location_on, theme),
              const SizedBox(height: 16),
              _inputField(
                _descriptionController,
                "Description (optional)",
                Icons.notes,
                theme,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _saveEvent,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              backgroundColor: theme.primaryColor,
            ),
            child: Text(
              widget.event == null ? "Save Event" : "Update Event",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Section title
  Widget _sectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: theme.textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  // Input field
  Widget _inputField(TextEditingController controller, String hint, IconData icon, ThemeData theme,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: theme.primaryColor),
        filled: true,
        fillColor: theme.cardColor,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // Date/time picker tile
  Widget _pickerTile(String label, String value, IconData icon, VoidCallback onTap, ThemeData theme) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.2 : 0.05),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7))),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(icon, size: 18, color: theme.primaryColor),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: TextStyle(fontWeight: FontWeight.w500, color: theme.textTheme.bodyLarge?.color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
