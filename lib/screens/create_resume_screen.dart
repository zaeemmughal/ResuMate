
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/resume_provider.dart';
import '../models/resume_model.dart';

class CreateResumeScreen extends StatefulWidget {
  final ResumeModel? editResume;

  const CreateResumeScreen({Key? key, this.editResume}) : super(key: key);

  @override
  State<CreateResumeScreen> createState() => _CreateResumeScreenState();
}

class _CreateResumeScreenState extends State<CreateResumeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _summaryController = TextEditingController();
  final _skillsController = TextEditingController();

  List<Experience> _experiences = [];
  List<Education> _educations = [];
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    if (widget.editResume != null) {
      _isEdit = true;
      _loadResumeData(widget.editResume!);
    }
  }

  void _loadResumeData(ResumeModel resume) {
    _titleController.text = resume.title;
    _fullNameController.text = resume.fullName;
    _emailController.text = resume.email;
    _phoneController.text = resume.phone;
    _addressController.text = resume.address;
    _summaryController.text = resume.summary;
    _skillsController.text = resume.skills.join(', ');
    _experiences = List.from(resume.experience);
    _educations = List.from(resume.education);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _summaryController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _generateSummary() async {
    if (_skillsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add some skills first')),
      );
      return;
    }

    final resumeProvider = Provider.of<ResumeProvider>(context, listen: false);

    try {
      final summary = await resumeProvider.generateSummary(
        jobTitle: _titleController.text.isNotEmpty ? _titleController.text : 'Professional',
        yearsOfExperience: _experiences.length,
        skills: _skillsController.text.split(',').map((s) => s.trim()).toList(),
      );

      setState(() {
        _summaryController.text = summary;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Summary generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveResume() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final resumeProvider = Provider.of<ResumeProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final resume = ResumeModel(
      id: _isEdit ? widget.editResume?.id : null,
      userId: user.uid,
      title: _titleController.text,
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      summary: _summaryController.text,
      experience: _experiences,
      education: _educations,
      skills: skills,
      createdAt: _isEdit ? (widget.editResume?.createdAt ?? DateTime.now()) : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      if (_isEdit && resume.id != null) {
        await resumeProvider.updateResume(user.uid, resume.id!, resume);
      } else {
        await resumeProvider.createResume(resume);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Resume updated successfully!' : 'Resume created successfully!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resumeProvider = Provider.of<ResumeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Resume' : 'Create Resume'),
        actions: [
          IconButton(
            icon: resumeProvider.isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(Icons.check),
            onPressed: resumeProvider.isLoading ? null : _saveResume,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Resume Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Resume Title *',
                hintText: 'e.g., Software Engineer Resume',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 24),

            // Personal Information Section
            Text(
              'Personal Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            const SizedBox(height: 8),

            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone *',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 24),

            // Professional Summary Section
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Professional Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: resumeProvider.isGenerating ? null : _generateSummary,
                  icon: resumeProvider.isGenerating
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('AI Generate'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            TextFormField(
              controller: _summaryController,
              decoration: const InputDecoration(
                hintText: 'Write your professional summary or use AI to generate',
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // Skills Section
            Text(
              'Skills',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            const SizedBox(height: 8),

            TextFormField(
              controller: _skillsController,
              decoration: const InputDecoration(
                hintText: 'Enter skills separated by commas (e.g., Flutter, Firebase, AI)',
                helperText: 'Separate skills with commas',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Experience Section
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Work Experience',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  onPressed: () => _showAddExperienceDialog(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            if (_experiences.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No work experience added yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ..._experiences.asMap().entries.map((entry) {
                final index = entry.key;
                final exp = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(exp.jobTitle),
                    subtitle: Text('${exp.company}\n${exp.startDate} - ${exp.endDate}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() => _experiences.removeAt(index));
                      },
                    ),
                  ),
                );
              }).toList(),

            const SizedBox(height: 24),

            // Education Section
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Education',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  onPressed: () => _showAddEducationDialog(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            if (_educations.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No education added yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ..._educations.asMap().entries.map((entry) {
                final index = entry.key;
                final edu = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(edu.degree),
                    subtitle: Text('${edu.institution}\n${edu.startDate} - ${edu.endDate}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() => _educations.removeAt(index));
                      },
                    ),
                  ),
                );
              }).toList(),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showAddExperienceDialog() {
    final titleCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final startDateCtrl = TextEditingController();
    final endDateCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Experience'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Job Title *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: companyCtrl,
                decoration: const InputDecoration(labelText: 'Company *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: startDateCtrl,
                decoration: const InputDecoration(labelText: 'Start Date (e.g., Jan 2020) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: endDateCtrl,
                decoration: const InputDecoration(labelText: 'End Date (e.g., Present) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty &&
                  companyCtrl.text.isNotEmpty &&
                  startDateCtrl.text.isNotEmpty &&
                  endDateCtrl.text.isNotEmpty) {
                setState(() {
                  _experiences.add(Experience(
                    jobTitle: titleCtrl.text,
                    company: companyCtrl.text,
                    startDate: startDateCtrl.text,
                    endDate: endDateCtrl.text,
                    description: descriptionCtrl.text,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddEducationDialog() {
    final degreeCtrl = TextEditingController();
    final institutionCtrl = TextEditingController();
    final startDateCtrl = TextEditingController();
    final endDateCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Education'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: degreeCtrl,
                decoration: const InputDecoration(labelText: 'Degree *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: institutionCtrl,
                decoration: const InputDecoration(labelText: 'Institution *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: startDateCtrl,
                decoration: const InputDecoration(labelText: 'Start Date (e.g., 2016) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: endDateCtrl,
                decoration: const InputDecoration(labelText: 'End Date (e.g., 2020) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (degreeCtrl.text.isNotEmpty &&
                  institutionCtrl.text.isNotEmpty &&
                  startDateCtrl.text.isNotEmpty &&
                  endDateCtrl.text.isNotEmpty) {
                setState(() {
                  _educations.add(Education(
                    degree: degreeCtrl.text,
                    institution: institutionCtrl.text,
                    startDate: startDateCtrl.text,
                    endDate: endDateCtrl.text,
                    description: descriptionCtrl.text,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
