import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/patient_service.dart';
import '../models/visit.dart';
import '../core/theme.dart';

class VisitFormScreen extends StatefulWidget {
  final String patientId;
  final VisitModel? visit; // Non-null if editing

  const VisitFormScreen({super.key, required this.patientId, this.visit});

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomsController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _prescriptionController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _visitDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.visit != null) {
      final v = widget.visit!;
      _symptomsController.text = v.symptoms ?? '';
      _diagnosisController.text = v.diagnosis ?? '';
      _treatmentController.text = v.treatment ?? '';
      _prescriptionController.text = v.prescription ?? '';
      _notesController.text = v.notes ?? '';
      _visitDate = v.date;
    }
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _prescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _visitDate = picked);
    }
  }

  Future<void> _saveVisit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    
    final payload = VisitModel(
      id: widget.visit?.id ?? '',
      patientId: widget.patientId,
      doctorId: widget.visit?.doctorId ?? '',
      date: _visitDate,
      symptoms: _symptomsController.text.trim().isEmpty ? null : _symptomsController.text.trim(),
      diagnosis: _diagnosisController.text.trim().isEmpty ? null : _diagnosisController.text.trim(),
      treatment: _treatmentController.text.trim().isEmpty ? null : _treatmentController.text.trim(),
      prescription: _prescriptionController.text.trim().isEmpty ? null : _prescriptionController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    try {
      final service = Provider.of<PatientService>(context, listen: false);
      if (widget.visit != null) {
        await service.updateVisit(widget.patientId, widget.visit!.id, payload);
      } else {
        await service.createVisit(widget.patientId, payload);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Consultation recorded successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save visit: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.visit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Update Visit Report' : 'New Clinical Consult'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Consult Details' : 'Record Consult Visit',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Log findings, diagnoses, treatment notes and prescription logs.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Visit Date
              InkWell(
                onTap: _selectDate,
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
                          const Text('Consult Date', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_visitDate.year}-${_visitDate.month.toString().padLeft(2, '0')}-${_visitDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Icon(Icons.calendar_month, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Symptoms
              TextFormField(
                controller: _symptomsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Presenting Symptoms',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Diagnosis
              TextFormField(
                controller: _diagnosisController,
                decoration: const InputDecoration(
                  labelText: 'Diagnosis *',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter a diagnosis';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Treatment
              TextFormField(
                controller: _treatmentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Treatment Plan / Actions',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              // Prescription
              TextFormField(
                controller: _prescriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Prescriptions',
                  alignLabelWithHint: true,
                  hintText: 'Metformin 500mg, Paracetamol 1g...',
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Internal Clinical Notes',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveVisit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Save Consult Changes' : 'Record Consult'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
