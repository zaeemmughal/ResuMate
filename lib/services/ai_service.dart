import 'dart:convert';
import 'package:http/http.dart' as http;

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';  // ← import config

class AIService {
  static const String _apiKey = AppConfig.groqApiKey;  // ✅ Clean reference
  static const String _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';
ss
  // Generate professional summary
  Future<String> generateSummary({
    required String jobTitle,
    required int yearsOfExperience,
    required List<String> skills,
    String? additionalInfo,
  }) async {
    final prompt = '''
Create a professional resume summary for someone with the following details:
- Job Title: $jobTitle
- Years of Experience: $yearsOfExperience
- Key Skills: ${skills.join(', ')}
${additionalInfo != null && additionalInfo.isNotEmpty ? '- Additional Info: $additionalInfo' : ''}

Write a compelling 3-4 sentence professional summary that highlights their expertise and value proposition. Make it impactful and ATS-friendly.
''';

    return await _callGroqAPI(prompt);
  }

  // Generate job description
  Future<String> generateJobDescription({
    required String jobTitle,
    required String company,
    required String duration,
    String? responsibilities,
  }) async {
    final prompt = '''
Create a professional job description for a resume with these details:
- Position: $jobTitle at $company
- Duration: $duration
${responsibilities != null && responsibilities.isNotEmpty ? '- Key areas: $responsibilities' : ''}

Write 3-5 bullet points describing achievements and responsibilities in a compelling way. Use action verbs and quantify achievements where possible. Make it ATS-friendly and impactful.
''';

    return await _callGroqAPI(prompt);
  }

  // Improve existing content
  Future<String> improveContent(String content, String contentType) async {
    final prompt = '''
Improve the following resume $contentType to make it more professional, impactful, and ATS-friendly:

$content

Rewrite it with stronger action verbs, clearer achievements, and better formatting. Keep it concise but impressive. Focus on quantifiable results and impact.
''';

    return await _callGroqAPI(prompt);
  }

  // Generate skills suggestions
  Future<List<String>> generateSkillsSuggestions(String jobTitle) async {
    final prompt = '''
List 10-15 relevant technical and soft skills for a $jobTitle position. 
Return ONLY the skills as a comma-separated list, nothing else. No numbering, no explanations.
Example format: Skill1, Skill2, Skill3, ...
''';

    final response = await _callGroqAPI(prompt);

    // Parse comma-separated skills
    return response
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  // Generate education description
  Future<String> generateEducationDescription({
    required String degree,
    required String institution,
    String? achievements,
  }) async {
    final prompt = '''
Write a brief 2-3 sentence description for this education entry on a resume:
- Degree: $degree
- Institution: $institution
${achievements != null && achievements.isNotEmpty ? '- Achievements: $achievements' : ''}

Focus on relevant coursework, honors, GPA (if high), and key achievements. Keep it professional and concise.
''';

    return await _callGroqAPI(prompt);
  }

  // Generate full resume content
  Future<Map<String, dynamic>> generateFullResumeContent({
    required String targetJobTitle,
    required String currentJobTitle,
    required int yearsOfExperience,
    required List<String> skills,
    String? additionalInfo,
  }) async {
    final prompt = '''
Create complete resume content for someone targeting a $targetJobTitle position. They currently work as $currentJobTitle with $yearsOfExperience years of experience.

Skills: ${skills.join(', ')}
${additionalInfo != null && additionalInfo.isNotEmpty ? 'Additional context: $additionalInfo' : ''}

Provide the following in a structured format:

SUMMARY:
[Write a 3-4 sentence professional summary]

JOB_DESCRIPTION_1:
[Write 4-5 bullet points for their most recent relevant role]

JOB_DESCRIPTION_2:
[Write 3-4 bullet points for their previous relevant role]

Use strong action verbs, quantify achievements, and make it ATS-friendly.
''';

    final response = await _callGroqAPI(prompt);

    // Parse the response
    final sections = _parseResumeResponse(response);
    return sections;
  }

  // Generate cover letter
  Future<String> generateCoverLetter({
    required String jobTitle,
    required String companyName,
    required String yourName,
    required List<String> skills,
    String? additionalInfo,
  }) async {
    final prompt = '''
Write a professional cover letter for:
- Applicant Name: $yourName
- Target Position: $jobTitle
- Company: $companyName
- Key Skills: ${skills.join(', ')}
${additionalInfo != null && additionalInfo.isNotEmpty ? '- Additional Info: $additionalInfo' : ''}

Create a compelling, personalized cover letter that highlights relevant experience and enthusiasm for the role. Keep it concise (3-4 paragraphs) and professional.
''';

    return await _callGroqAPI(prompt);
  }

  // Private method to call Groq API
  Future<String> _callGroqAPI(String prompt) async {
    try {
      // Validate API key
      if (_apiKey.isEmpty || _apiKey == 'YOUR_GROQ_API_KEY_HERE') {
        throw Exception(
            'Please add your FREE Groq API key in lib/services/ai_service.dart\n'
                'Get your API key from: https://console.groq.com/\n'
                'It\'s completely FREE and SUPER FAST!'
        );
      }

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1024,
          'top_p': 1,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Extract text from Groq response
        if (data['choices'] != null &&
            data['choices'].isNotEmpty &&
            data['choices'][0]['message'] != null &&
            data['choices'][0]['message']['content'] != null) {
          return data['choices'][0]['message']['content'].toString().trim();
        }

        throw Exception('Invalid response format from API');
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body);
        throw Exception(
            'API Error: ${errorData['error']?['message'] ?? 'Bad request'}'
        );
      } else if (response.statusCode == 401) {
        throw Exception(
            'Invalid API key. Please check your Groq API key.\n'
                'Get a new one from: https://console.groq.com/'
        );
      } else if (response.statusCode == 429) {
        throw Exception(
            'Rate limit exceeded. Please wait a moment.\n'
                'Free tier: 30 requests/minute'
        );
      } else {
        throw Exception(
            'API Error: ${response.statusCode} - ${response.body}'
        );
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}. Check your internet connection.');
    } on FormatException catch (e) {
      throw Exception('Invalid response format: ${e.message}');
    } catch (e) {
      if (e.toString().contains('API key')) {
        rethrow;
      }
      throw Exception('Failed to generate content: ${e.toString()}');
    }
  }

  // Parse resume response into sections
  Map<String, dynamic> _parseResumeResponse(String response) {
    final result = <String, dynamic>{};

    try {
      // Extract SUMMARY section
      final summaryMatch = RegExp(
        r'SUMMARY:\s*\n([\s\S]*?)(?=\n\nJOB_DESCRIPTION|$)',
        multiLine: true,
      ).firstMatch(response);

      if (summaryMatch != null) {
        result['summary'] = summaryMatch.group(1)?.trim() ?? '';
      }

      // Extract JOB_DESCRIPTION_1 section
      final job1Match = RegExp(
        r'JOB_DESCRIPTION_1:\s*\n([\s\S]*?)(?=\n\nJOB_DESCRIPTION_2|$)',
        multiLine: true,
      ).firstMatch(response);

      if (job1Match != null) {
        result['jobDescription1'] = job1Match.group(1)?.trim() ?? '';
      }

      // Extract JOB_DESCRIPTION_2 section
      final job2Match = RegExp(
        r'JOB_DESCRIPTION_2:\s*\n([\s\S]*?)$',
        multiLine: true,
      ).firstMatch(response);

      if (job2Match != null) {
        result['jobDescription2'] = job2Match.group(1)?.trim() ?? '';
      }
    } catch (e) {
      // If parsing fails, return the full response
      result['raw'] = response;
    }

    return result;
  }

  // Test API connection
  Future<bool> testAPIConnection() async {
    try {
      await _callGroqAPI('Say "API connection successful" in exactly those words.');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get API status message
  Future<String> getAPIStatus() async {
    try {
      if (_apiKey.isEmpty || _apiKey == 'YOUR_GROQ_API_KEY_HERE') {
        return 'API key not configured';
      }

      final isConnected = await testAPIConnection();
      return isConnected ? 'Connected to Groq (FREE)' : 'Connection failed';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
}