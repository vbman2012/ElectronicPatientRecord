import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/patient_service.dart';
import '../models/patient.dart';
import '../core/theme.dart';
import 'patient_detail_screen.dart';
import 'patient_form_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final _searchController = TextEditingController();
  String _selectedGender = 'All';
  String _selectedBloodType = 'All';
  int _currentPage = 1;
  int _totalPatients = 0;
  List<PatientModel> _patients = [];
  bool _isLoading = false;

  final List<String> _genders = ['All', 'male', 'female', 'other'];
  final List<String> _bloodTypes = ['All', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPatients() async {
    setState(() => _isLoading = true);
    try {
      final patientService = Provider.of<PatientService>(context, listen: false);
      final result = await patientService.getPatients(
        search: _searchController.text.trim(),
        gender: _selectedGender,
        bloodType: _selectedBloodType,
        page: _currentPage,
        size: 10,
      );
      setState(() {
        _patients = result['items'];
        _totalPatients = result['total'];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _triggerSearch() {
    setState(() => _currentPage = 1);
    _fetchPatients();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Registry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PatientFormScreen()),
              ).then((_) => _fetchPatients());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search patients by name or ID...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _triggerSearch();
                                },
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _triggerSearch(),
                    ),
                    const SizedBox(height: 16),
                    
                    // Filter dropdowns
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedGender,
                            decoration: const InputDecoration(
                              labelText: 'Gender',
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: _genders.map((g) {
                              return DropdownMenuItem(value: g, child: Text(g));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedGender = val);
                                _triggerSearch();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBloodType,
                            decoration: const InputDecoration(
                              labelText: 'Blood Type',
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: _bloodTypes.map((bt) {
                              return DropdownMenuItem(value: bt, child: Text(bt));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedBloodType = val);
                                _triggerSearch();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Patients List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _patients.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.group_outlined, size: 64, color: AppTheme.textMuted),
                            const SizedBox(height: 16),
                            const Text('No patients match search parameters.'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _selectedGender = 'All';
                                  _selectedBloodType = 'All';
                                });
                                _triggerSearch();
                              },
                              child: const Text('Reset Filters'),
                            )
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchPatients,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _patients.length,
                          itemBuilder: (context, index) {
                            final p = _patients[index];
                            final age = DateTime.now().year - p.dateOfBirth.year;
                            return Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: p.gender == 'male'
                                      ? AppTheme.primaryColor.withOpacity(0.2)
                                      : p.gender == 'female'
                                          ? Colors.pink.withOpacity(0.2)
                                          : AppTheme.secondaryColor.withOpacity(0.2),
                                  child: Icon(
                                    p.gender == 'female' ? Icons.female : Icons.male,
                                    color: p.gender == 'female' ? Colors.pinkAccent : AppTheme.primaryColor,
                                  ),
                                ),
                                title: Text(
                                  p.fullName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'ID: ${p.patientId} • Age: $age • Blood: ${p.bloodType ?? "N/A"}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => PatientDetailScreen(patient: p)),
                                  ).then((_) => _fetchPatients());
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),

          // Pagination
          if (_totalPatients > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${_patients.length} of $_totalPatients',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 16),
                        onPressed: _currentPage > 1
                            ? () {
                                setState(() => _currentPage--);
                                _fetchPatients();
                              }
                            : null,
                      ),
                      Text('Page $_currentPage', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        onPressed: (_currentPage * 10) < _totalPatients
                            ? () {
                                setState(() => _currentPage++);
                                _fetchPatients();
                              }
                            : null,
                      ),
                    ],
                  )
                ],
              ),
            )
        ],
      ),
    );
  }
}
