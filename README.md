# ResuMate 📄✨
### AI-Powered Resume Builder — Built with Flutter & Groq

ResuMate is a cross-platform mobile application that helps users create professional, ATS-friendly resumes using the power of AI. Built with Flutter and powered by the Groq LLM API (Llama 3.3 70B), it generates compelling resume content in seconds.

---

## 🚀 Features

- **AI-Generated Content** — Auto-generate professional summaries, job descriptions, and skill suggestions
- **Cover Letter Generator** — Create personalized cover letters for any job application
- **ATS-Friendly Output** — All generated content is optimized for Applicant Tracking Systems
- **PDF Export** — Download your resume as a polished PDF
- **Firebase Auth** — Secure login and registration with email/password
- **Cloud Storage** — Save and manage multiple resumes with Firestore
- **User Profiles** — Manage your personal information and resume history
- **Cross-Platform** — Runs on Android, iOS, Web, macOS, and Windows

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| AI Engine | Groq API — Llama 3.3 70B |
| Authentication | Firebase Auth |
| Database | Cloud Firestore |
| PDF Generation | Custom PDF Generator |
| State Management | Provider |

---

## 📁 Project Structure

```
lib/
├── config/
│   └── app_config.dart        # API keys (gitignored)
├── models/
│   ├── resume_model.dart      # Resume data model
│   └── user_model.dart        # User data model
├── providers/
│   ├── auth_provider.dart     # Authentication state
│   └── resume_provider.dart   # Resume state management
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── create_resume_screen.dart
│   ├── resume_detail_screen.dart
│   └── profile_screen.dart
├── services/
│   ├── ai_service.dart        # Groq API integration
│   ├── auth_service.dart      # Firebase Auth service
│   └── firestore_service.dart # Firestore CRUD operations
├── utils/
│   └── pdf_generator.dart     # PDF export utility
└── main.dart
```

---

## ⚙️ Getting Started

### Prerequisites
- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- A free [Groq API key](https://console.groq.com/)
- A Firebase project

### Installation

**1. Clone the repository**
```bash
git clone https://github.com/zaeemmughal/ResuMate.git
cd ResuMate
```

**2. Install dependencies**
```bash
flutter pub get
```

**3. Configure API keys**

Create the file `lib/config/app_config.dart`:
```dart
class AppConfig {
  static const String groqApiKey = 'your_groq_api_key_here';
}
```

**4. Set up Firebase**

- Create a project at [console.firebase.google.com](https://console.firebase.google.com)
- Enable **Authentication** (Email/Password) and **Firestore**
- Download `google-services.json` and place it in `android/app/`
- Run `flutterfire configure` to generate `lib/firebase_options.dart`

**5. Run the app**
```bash
flutter run
```

---

## 🔐 Environment & Security

The following files are **gitignored** and must be created locally:

| File | Purpose |
|---|---|
| `lib/config/app_config.dart` | Groq API key |
| `lib/firebase_options.dart` | Firebase configuration |
| `android/app/google-services.json` | Firebase Android config |

> ⚠️ Never commit API keys or Firebase config files to version control.

---

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you'd like to change.

---

## 📄 License

This project is licensed under the MIT License.

---

## 👤 Author

**Zaeem Mughal**
- GitHub: [@zaeemmughal](https://github.com/zaeemmughal)
