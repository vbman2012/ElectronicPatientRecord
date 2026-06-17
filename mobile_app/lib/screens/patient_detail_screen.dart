import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/patient_service.dart';
import '../models/patient.dart';
import '../models/visit.dart';
import '../models/tracker.dart';
import '../models/document.dart';
import '../core/theme.dart';
import '../core/api_client.dart';
import 'patient_form_screen.dart';
import 'visit_form_screen.dart';
import 'vitals_log_screen.dart';
import 'scan_document_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> with SingleTickerProviderStateMixin {
  late PatientModel _patient;
  late TabController _tabController;
  bool _isLoading = false;

  // Data pools
  List<dynamic> _timeline = [];
  List<VisitModel> _visits = [];
  List<SugarReadingModel> _sugarReadings = [];
  List<BloodPressureReadingModel> _bpReadings = [];
  List<DocumentModel> _documents = [];

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
    _tabController = TabController(length: 4, vsync: this);
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final service = Provider.of<PatientService>(context, listen: false);
      
      // Update patient metadata from API first
      final p = await service.getPatient(_patient.id);
      
      final timeline = await service.getPatientTimeline(_patient.id);
      final visits = await service.getVisits(_patient.id);
      final sugars = await service.getSugarReadings(_patient.id);
      final bps = await service.getBpReadings(_patient.id);
      final docs = await service.getDocuments(_patient.id);

      if (mounted) {
        setState(() {
          _patient = p;
          _timeline = timeline;
          _visits = visits;
          _sugarReadings = sugars;
          _bpReadings = bps;
          _documents = docs;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to sync clinical data: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePatient() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient Record?'),
        content: const Text('This will soft-delete this patient and hide all clinical history. This action can be audited.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Soft Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final service = Provider.of<PatientService>(context, listen: false);
        await service.deletePatient(_patient.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Patient record archived.')));
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.errorColor),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final age = DateTime.now().year - _patient.dateOfBirth.year;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_patient.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            tooltip: 'Edit demographics',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PatientFormScreen(patient: _patient)),
              ).then((updated) {
                if (updated == true) _loadAllData();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
            tooltip: 'Delete patient record',
            onPressed: _deletePatient,
          ),
        ],
      ),
      body: _isLoading && _timeline.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Top Identity Summary Card
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _patient.fullName,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Patient ID: ${_patient.patientId} • Age: $age • ${_patient.gender.toUpperCase()}',
                                    style: const TextStyle(color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                                ),
                                child: Text(
                                  'Blood: ${_patient.bloodType ?? "N/A"}',
                                  style: const TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 32),
                          if (_patient.allergies != null && _patient.allergies!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Allergies: ${_patient.allergies}',
                                      style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_patient.chronicDiseases != null && _patient.chronicDiseases!.isNotEmpty)
                            Row(
                              children: [
                                const Icon(Icons.medical_services_outlined, color: AppTheme.warningColor, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Chronic: ${_patient.chronicDiseases}',
                                    style: const TextStyle(color: AppTheme.warningColor, fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Tab Bar
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppTheme.primaryColor,
                  labelColor: AppTheme.primaryColor,
                  unselectedLabelColor: AppTheme.textSecondary,
                  tabs: const [
                    Tab(text: 'Timeline', icon: Icon(Icons.history_rounded, size: 20)),
                    Tab(text: 'Visits', icon: Icon(Icons.medical_services_rounded, size: 20)),
                    Tab(text: 'Vitals', icon: Icon(Icons.monitor_heart_rounded, size: 20)),
                    Tab(text: 'Documents', icon: Icon(Icons.folder_open_rounded, size: 20)),
                  ],
                ),

                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTimelineTab(),
                      _buildVisitsTab(),
                      _buildVitalsTab(),
                      _buildDocumentsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // --- Tab 1: Timeline Feed ---
  Widget _buildTimelineTab() {
    if (_timeline.isEmpty) {
      return const Center(child: Text('No timeline events recorded yet.'));
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _timeline.length,
        itemBuilder: (context, index) {
          final event = _timeline[index] as Map<String, dynamic>;
          final type = event['event_type'] as String? ?? 'event';
          final dateStr = event['date'] as String? ?? '';
          final title = event['title'] as String? ?? '';
          final subtitle = event['subtitle'] as String? ?? '';
          
          final formattedTime = dateStr.isNotEmpty 
              ? DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(dateStr))
              : '';
          
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getTimelineEventColor(type).withOpacity(0.1),
                child: Icon(_getTimelineEventIcon(type), color: _getTimelineEventColor(type)),
              ),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                  if (formattedTime.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(formattedTime, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Tab 2: Consult Visits ---
  Widget _buildVisitsTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => VisitFormScreen(patientId: _patient.id)),
          ).then((saved) {
            if (saved == true) _loadAllData();
          });
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        child: _visits.isEmpty
            ? const Center(child: Text('No consult visits recorded.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _visits.length,
                itemBuilder: (context, index) {
                  final v = _visits[index];
                  final formattedDate = DateFormat('yyyy-MM-dd').format(v.date);
                  return Card(
                    child: ExpansionTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.surfaceColor,
                        child: Icon(Icons.health_and_safety_outlined, color: AppTheme.secondaryColor),
                      ),
                      title: Text(
                        v.diagnosis ?? 'General Consult',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Date: $formattedDate'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildDetailRow('Symptoms', v.symptoms),
                              _buildDetailRow('Treatment Plan', v.treatment),
                              _buildDetailRow('Prescriptions', v.prescription),
                              _buildDetailRow('Clinical Notes', v.notes),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => VisitFormScreen(
                                            patientId: _patient.id,
                                            visit: v,
                                          ),
                                        ),
                                      ).then((saved) {
                                        if (saved == true) _loadAllData();
                                      });
                                    },
                                    icon: const Icon(Icons.edit, size: 16),
                                    label: const Text('Edit'),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: () async {
                                      final delete = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Delete Visit?'),
                                          content: const Text('This will delete this visit consult card permanently.'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (delete == true) {
                                        await Provider.of<PatientService>(context, listen: false).deleteVisit(_patient.id, v.id);
                                        _loadAllData();
                                      }
                                    },
                                    icon: const Icon(Icons.delete, color: AppTheme.errorColor, size: 16),
                                    label: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  // --- Tab 3: Vitals Log ---
  Widget _buildVitalsTab() {
    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'sugar',
            backgroundColor: AppTheme.secondaryColor,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VitalsLogScreen(patientId: _patient.id, type: VitalType.sugar)),
              ).then((saved) {
                if (saved == true) _loadAllData();
              });
            },
            child: const Icon(Icons.opacity),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'bp',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VitalsLogScreen(patientId: _patient.id, type: VitalType.bp)),
              ).then((saved) {
                if (saved == true) _loadAllData();
              });
            },
            child: const Icon(Icons.favorite),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Glucose Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Blood Glucose Logs', style: Theme.of(context).textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => VitalsLogScreen(patientId: _patient.id, type: VitalType.sugar)),
                      ).then((saved) {
                        if (saved == true) _loadAllData();
                      });
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Log Sugar'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_sugarReadings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No glucose logs recorded yet.', textAlign: TextAlign.center),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _sugarReadings.length,
                  itemBuilder: (context, index) {
                    final s = _sugarReadings[index];
                    final formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(s.recordedAt);
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.circle,
                          color: s.isAbnormal ? AppTheme.errorColor : AppTheme.successColor,
                          size: 16,
                        ),
                        title: Text(
                          '${s.readingValue.toStringAsFixed(0)} mg/dL (${s.readingType.toUpperCase()})',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: s.isAbnormal ? AppTheme.errorColor : AppTheme.successColor,
                          ),
                        ),
                        subtitle: Text('$formattedTime • Notes: ${s.notes ?? "None"}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, size: 18),
                          onPressed: () async {
                            await Provider.of<PatientService>(context, listen: false).deleteSugarReading(_patient.id, s.id);
                            _loadAllData();
                          },
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 24),

              // BP Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Blood Pressure & Pulse Logs', style: Theme.of(context).textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => VitalsLogScreen(patientId: _patient.id, type: VitalType.bp)),
                      ).then((saved) {
                        if (saved == true) _loadAllData();
                      });
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Log BP'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_bpReadings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No blood pressure logs recorded yet.', textAlign: TextAlign.center),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _bpReadings.length,
                  itemBuilder: (context, index) {
                    final bp = _bpReadings[index];
                    final formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(bp.recordedAt);
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.circle,
                          color: bp.isAbnormal ? AppTheme.errorColor : AppTheme.successColor,
                          size: 16,
                        ),
                        title: Text(
                          '${bp.systolic}/${bp.diastolic} mmHg (Pulse: ${bp.pulse} bpm)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: bp.isAbnormal ? AppTheme.errorColor : AppTheme.successColor,
                          ),
                        ),
                        subtitle: Text('$formattedTime • Notes: ${bp.notes ?? "None"}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, size: 18),
                          onPressed: () async {
                            await Provider.of<PatientService>(context, listen: false).deleteBpReading(_patient.id, bp.id);
                            _loadAllData();
                          },
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Tab 4: Medical Documents & Uploads ---
  Widget _buildDocumentsTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ScanDocumentScreen(patientId: _patient.id)),
          ).then((saved) {
            if (saved == true) _loadAllData();
          });
        },
        child: const Icon(Icons.upload_file),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        child: _documents.isEmpty
            ? const Center(child: Text('No medical files uploaded yet.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _documents.length,
                itemBuilder: (context, index) {
                  final doc = _documents[index];
                  final formattedDate = DateFormat('yyyy-MM-dd').format(doc.documentDate);
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.darkBackground,
                        child: Icon(Icons.article_outlined, color: AppTheme.primaryLight),
                      ),
                      title: Text(
                        doc.fileName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Category: ${doc.category.toUpperCase()} • $formattedDate\nIssuer: ${doc.issuingAuthority ?? "N/A"}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.file_download, color: AppTheme.primaryColor),
                            onPressed: () {
                              // Simulate or trigger download URL action
                              final downloadUrl = '${ApiClient().baseUrl}/patients/${_patient.id}/documents/${doc.id}/download';
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Download Document'),
                                  content: Text('File available at:\n$downloadUrl'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Close'),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete File?'),
                                  content: const Text('This will delete the file permanently.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await Provider.of<PatientService>(context, listen: false).deleteDocument(_patient.id, doc.id);
                                _loadAllData();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String? val) {
    if (val == null || val.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(val, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Color _getTimelineEventColor(String type) {
    switch (type.toLowerCase()) {
      case 'visit':
        return AppTheme.secondaryColor;
      case 'sugar':
        return Colors.orange;
      case 'bp':
        return AppTheme.errorColor;
      case 'document':
        return AppTheme.primaryLight;
      default:
        return AppTheme.textMuted;
    }
  }

  IconData _getTimelineEventIcon(String type) {
    switch (type.toLowerCase()) {
      case 'visit':
        return Icons.medical_services;
      case 'sugar':
        return Icons.bloodtype;
      case 'bp':
        return Icons.favorite;
      case 'document':
        return Icons.description;
      default:
        return Icons.info_outline;
    }
  }
}
