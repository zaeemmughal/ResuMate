import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/resume_model.dart';

class PDFGenerator {
  static Future<void> generateAndDownloadResume(ResumeModel resume) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Header Section
            _buildHeader(resume),
            pw.SizedBox(height: 20),
            pw.Divider(thickness: 2),
            pw.SizedBox(height: 20),

            // Professional Summary
            _buildSection('PROFESSIONAL SUMMARY', resume.summary),
            pw.SizedBox(height: 20),

            // Experience Section
            if (resume.experience.isNotEmpty) ...[
              _buildSectionTitle('WORK EXPERIENCE'),
              pw.SizedBox(height: 10),
              ...resume.experience.map((exp) => _buildExperience(exp)),
            ],

            // Education Section
            if (resume.education.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              _buildSectionTitle('EDUCATION'),
              pw.SizedBox(height: 10),
              ...resume.education.map((edu) => _buildEducation(edu)),
            ],

            // Skills Section
            if (resume.skills.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              _buildSectionTitle('SKILLS'),
              pw.SizedBox(height: 10),
              _buildSkills(resume.skills),
            ],
          ];
        },
      ),
    );

    // Save and share the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildHeader(ResumeModel resume) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          resume.fullName.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue900,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          children: [
            pw.Text(
              resume.email,
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(width: 20),
            pw.Text(
              resume.phone,
              style: const pw.TextStyle(fontSize: 11),
            ),
          ],
        ),
        if (resume.address.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            resume.address,
            style: const pw.TextStyle(fontSize: 11),
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue900,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          height: 2,
          width: 50,
          color: PdfColors.blue900,
        ),
      ],
    );
  }

  static pw.Widget _buildSection(String title, String content) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        pw.SizedBox(height: 10),
        pw.Text(
          content,
          style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5),
          textAlign: pw.TextAlign.justify,
        ),
      ],
    );
  }

  static pw.Widget _buildExperience(Experience exp) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 15),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                exp.jobTitle,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${exp.startDate} - ${exp.endDate}',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            exp.company,
            style: pw.TextStyle(
              fontSize: 11,
              fontStyle: pw.FontStyle.italic,
              color: PdfColors.grey800,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            exp.description,
            style: const pw.TextStyle(fontSize: 10, lineSpacing: 1.4),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildEducation(Education edu) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 15),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                edu.degree,
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${edu.startDate} - ${edu.endDate}',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            edu.institution,
            style: pw.TextStyle(
              fontSize: 11,
              fontStyle: pw.FontStyle.italic,
              color: PdfColors.grey800,
            ),
          ),
          if (edu.description.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              edu.description,
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildSkills(List<String> skills) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue50,
            border: pw.Border.all(color: PdfColors.blue900, width: 1),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Text(
            skill,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.blue900,
            ),
          ),
        );
      }).toList(),
    );
  }
}