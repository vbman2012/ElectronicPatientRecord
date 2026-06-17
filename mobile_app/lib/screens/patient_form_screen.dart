import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/patient_service.dart';
import '../models/patient.dart';
import '../core/theme.dart';

class PatientFormScreen extends StatefulWidget {
  final PatientModel? patient; // If not null, we are editing

  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _chronicDiseasesController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _gender = 'male';
  String _bloodType = 'A+';
  DateTime _dob = DateTime.now().subtract(const Duration(days: 365 * 30)); // default 30 years old
  bool _isSaving = false;

  final List<String> _genders = ['male', 'female', 'other'];
  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    if (widget.patient != null) {
      final p = widget.patient!;
      _fullNameController.text = p.fullName;
      _phoneController.text = p.phone ?? '';
      _addressController.text = p.address ?? '';
      _allergiesController.text = p.allergies ?? '';
      _chronicDiseasesController.text = p.chronicDiseases ?? '';
      _notesController.text = p.notes ?? '';
      _gender = p.gender;
      _bloodType = p.bloodType ?? 'A+';
      _dob = p.dateOfBirth;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _allergiesController.dispose();
    _chronicDiseasesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    
    final payload = PatientModel(
      id: widget.patient?.id ?? '',
      patientId: widget.patient?.patientId ?? '',
      fullName: _fullNameController.text.trim(),
      gender: _gender,
      dateOfBirth: _dob,
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      bloodType: _bloodType,
      allergies: _allergiesController.text.trim().isEmpty ? null : _allergiesController.text.trim(),
      chronicDiseases: _chronicDiseasesController.text.trim().isEmpty ? null : _chronicDiseasesController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.patient?.createdAt ?? DateTime.now(),
    );

    try {
      final patientService = Provider.of<PatientService>(context, listen: false);
      if (widget.patient != null) {
        await patientService.updatePatient(widget.patient!.id, payload);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Patient record updated successfully')),
          );
          Navigator.pop(context, true);
        }
      } else {
        await patientService.createPatient(payload);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Patient registered successfully')),
          );
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.patient != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Demographics' : 'Register New Patient'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Update Patient Identity' : 'Clinical Registration',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Complete all demographics and chronic notes for clinical safety.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Full Name
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) {
                  if (val == null || val.trim().length < 2) return 'Enter full name (min 2 chars)';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Gender & Blood Type Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender *',
                      ),
                      items: _genders.map((g) {
                        return DropdownMenuItem(value: g, child: Text(g));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _gender = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _bloodType,
                      decoration: const InputDecoration(
                        labelText: 'Blood Type *',
                      ),
                      items: _bloodTypes.map((bt) {
                        return DropdownMenuItem(value: bt, child: Text(bt));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _bloodType = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // DOB selector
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
                          const Text('Date of Birth *', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_dob.year}-${_dob.month.toString().padLeft(2, '0')}-${_dob.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Icon(Icons.calendar_today_outlined, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Address
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Allergies
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Allergies & Drug Hypersensitivity',
                  prefixIcon: Icon(Icons.warning_amber_rounded),
                  hintText: 'Penicillin, Peanuts, Sulfa...',
                ),
              ),
              const SizedBox(height: 16),

              // Chronic Diseases
              TextFormField(
                controller: _chronicDiseasesController,
                decoration: const InputDecoration(
                  labelText: 'Chronic Conditions',
                  prefixIcon: Icon(Icons.medical_services_outlined),
                  hintText: 'Diabetes Type 2, Hypertension, Asthma...',
                ),
              ),
              const SizedBox(height: 16),

              // General Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Clinical Notes',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 40.0),
                    child: Icon(Icons.notes),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveForm,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Complete Registration'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
