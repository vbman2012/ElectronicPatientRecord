import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/patient_service.dart';
import '../models/tracker.dart';
import '../core/theme.dart';

enum VitalType { sugar, bp }

class VitalsLogScreen extends StatefulWidget {
  final String patientId;
  final VitalType type;

  const VitalsLogScreen({super.key, required this.patientId, required this.type});

  @override
  State<VitalsLogScreen> createState() => _VitalsLogScreenState();
}

class _VitalsLogScreenState extends State<VitalsLogScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Sugar fields
  final _sugarValueController = TextEditingController(text: '120');
  String _sugarType = 'random'; // fasting, postprandial, bedtime, random
  final List<String> _sugarTypes = ['fasting', 'postprandial', 'bedtime', 'random'];

  // BP fields
  final _systolicController = TextEditingController(text: '120');
  final _diastolicController = TextEditingController(text: '80');
  final _pulseController = TextEditingController(text: '72');

  // Common fields
  final _notesController = TextEditingController();
  DateTime _recordedTime = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _sugarValueController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _recordedTime,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_recordedTime),
      );
      if (pickedTime != null) {
        setState(() {
          _recordedTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveVitals() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final service = Provider.of<PatientService>(context, listen: false);

    try {
      if (widget.type == VitalType.sugar) {
        final val = double.parse(_sugarValueController.text);
        final reading = SugarReadingModel(
          id: '',
          patientId: widget.patientId,
          recordedById: '',
          readingValue: val,
          readingType: _sugarType,
          recordedAt: _recordedTime,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );
        await service.logSugarReading(widget.patientId, reading);
      } else {
        final sys = int.parse(_systolicController.text);
        final dia = int.parse(_diastolicController.text);
        final pulse = int.parse(_pulseController.text);
        final reading = BloodPressureReadingModel(
          id: '',
          patientId: widget.patientId,
          recordedById: '',
          systolic: sys,
          diastolic: dia,
          pulse: pulse,
          recordedAt: _recordedTime,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );
        await service.logBpReading(widget.patientId, reading);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vitals reading logged successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to log vitals: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSugar = widget.type == VitalType.sugar;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSugar ? 'Log Blood Glucose' : 'Log Blood Pressure'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isSugar ? 'Glucose Vitals Intake' : 'Cardio/Pulse Vitals Intake',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                isSugar 
                    ? 'Enter reading in mg/dL. Abnormal thresholds (>= 100 fasting, >= 140 post) will trigger red flags.'
                    : 'Enter Systolic/Diastolic. Abnormal thresholds (>= 120 / >= 80) will trigger red flags.',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Date Time Selector
              InkWell(
                onTap: _selectTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderCol),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Recorded Timestamp', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_recordedTime.year}-${_recordedTime.month.toString().padLeft(2, '0')}-${_recordedTime.day.toString().padLeft(2, '0')} '
                            '${_recordedTime.hour.toString().padLeft(2, '0')}:${_recordedTime.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Icon(Icons.timer_outlined, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Specific fields
              if (isSugar) ...[
                // Sugar Value
                TextFormField(
                  controller: _sugarValueController,
                  decoration: const InputDecoration(
                    labelText: 'Glucose Level (mg/dL) *',
                    prefixIcon: Icon(Icons.opacity_rounded),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (val == null || double.tryParse(val) == null) return 'Please enter a numeric value';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Sugar Type
                DropdownButtonFormField<String>(
                  value: _sugarType,
                  decoration: const InputDecoration(
                    labelText: 'Intake context *',
                  ),
                  items: _sugarTypes.map((t) {
                    return DropdownMenuItem(value: t, child: Text(t.toUpperCase()));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _sugarType = val);
                  },
                ),
              ] else ...[
                // Systolic
                TextFormField(
                  controller: _systolicController,
                  decoration: const InputDecoration(
                    labelText: 'Systolic mmHg (High Value) *',
                    prefixIcon: Icon(Icons.favorite_rounded),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    final n = int.tryParse(val ?? '');
                    if (n == null || n < 40 || n > 250) return 'Enter valid systolic (40-250)';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Diastolic
                TextFormField(
                  controller: _diastolicController,
                  decoration: const InputDecoration(
                    labelText: 'Diastolic mmHg (Low Value) *',
                    prefixIcon: Icon(Icons.heart_broken_rounded),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    final n = int.tryParse(val ?? '');
                    if (n == null || n < 30 || n > 150) return 'Enter valid diastolic (30-150)';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Pulse
                TextFormField(
                  controller: _pulseController,
                  decoration: const InputDecoration(
                    labelText: 'Pulse Rate (BPM) *',
                    prefixIcon: Icon(Icons.monitor_heart_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    final n = int.tryParse(val ?? '');
                    if (n == null || n < 30 || n > 220) return 'Enter valid pulse (30-220)';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observations / Notes',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveVitals,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Log Vitals'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
