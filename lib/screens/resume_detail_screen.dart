import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/resume_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/pdf_generator.dart';
import 'create_resume_screen.dart';

class ResumeDetailScreen extends StatelessWidget {
  const ResumeDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final resumeProvider = Provider.of<ResumeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final resume = resumeProvider.currentResume;

    if (resume == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resume')),
        body: const Center(child: Text('No resume selected')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(resume.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateResumeScreen(editResume: resume),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              try {
                await PDFGenerator.generateAndDownloadResume(resume);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PDF generated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Personal Information
          _buildSection(
            context,
            'Personal Information',
            Icons.person,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resume.fullName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.email, resume.email),
                _buildInfoRow(Icons.phone, resume.phone),
                if (resume.address.isNotEmpty)
                  _buildInfoRow(Icons.location_on, resume.address),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Professional Summary
          if (resume.summary.isNotEmpty)
            _buildSection(
              context,
              'Professional Summary',
              Icons.description,
              Text(
                resume.summary,
                style: const TextStyle(height: 1.5, fontSize: 15),
              ),
            ),

          const SizedBox(height: 16),

          // Skills
          if (resume.skills.isNotEmpty)
            _buildSection(
              context,
              'Skills',
              Icons.star,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: resume.skills.map((skill) {
                  return Chip(
                    label: Text(skill),
                    backgroundColor: Colors.blue[50],
                    labelStyle: TextStyle(color: Colors.blue[700]),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 16),

          // Work Experience
          if (resume.experience.isNotEmpty)
            _buildSection(
              context,
              'Work Experience',
              Icons.work,
              Column(
                children: resume.experience.map((exp) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exp.jobTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exp.company,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${exp.startDate} - ${exp.endDate}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (exp.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            exp.description,
                            style: const TextStyle(height: 1.5),
                          ),
                        ],
                        if (resume.experience.last != exp)
                          const Divider(height: 24),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 16),

          // Education
          if (resume.education.isNotEmpty)
            _buildSection(
              context,
              'Education',
              Icons.school,
              Column(
                children: resume.education.map((edu) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          edu.degree,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          edu.institution,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${edu.startDate} - ${edu.endDate}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (edu.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            edu.description,
                            style: const TextStyle(height: 1.5),
                          ),
                        ],
                        if (resume.education.last != edu)
                          const Divider(height: 24),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 24),

          // Delete Button
          if (resume.id != null)
            ElevatedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Resume'),
                    content: const Text(
                      'Are you sure you want to delete this resume? This action cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true && authProvider.currentUser != null) {
                  try {
                    await resumeProvider.deleteResume(
                      authProvider.currentUser!.uid,
                      resume.id!,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Resume deleted successfully')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              icon: const Icon(Icons.delete),
              label: const Text('Delete Resume'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context,
      String title,
      IconData icon,
      Widget content,
      ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}