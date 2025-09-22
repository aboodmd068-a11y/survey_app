import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// 🔧 بدّل القيم أدناه من Firebase Console (Web app config)
const FirebaseOptions webOptions = FirebaseOptions(
  apiKey: 'PASTE_API_KEY_HERE',
  appId: 'PASTE_APP_ID_HERE',
  messagingSenderId: 'PASTE_SENDER_ID_HERE',
  projectId: 'PASTE_PROJECT_ID_HERE',
  authDomain: 'PASTE_AUTH_DOMAIN_HERE',
  storageBucket: 'PASTE_STORAGE_BUCKET_HERE',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // الويب يحتاج options، المنصات الأخرى تقرأ من google-services.json/Info.plist
  if (kIsWeb) {
    await Firebase.initializeApp(options: webOptions);
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Survey App',
      theme: ThemeData(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _status = 'جاهز';

  Future<void> _testWrite() async {
    setState(() => _status = 'جارٍ الكتابة إلى Firestore...');
    try {
      await FirebaseFirestore.instance
          .collection('test')
          .doc('hello')
          .set({
        'from': kIsWeb ? 'web' : 'mobile',
        'time': FieldValue.serverTimestamp(),
      });

      setState(() => _status = 'تمت الكتابة بنجاح ✅');
    } catch (e) {
      setState(() => _status = 'فشل: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey App - Web Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اضغط الزر لتجربة الكتابة على Firestore'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _testWrite,
              child: const Text('Test Firestore Write'),
            ),
            const SizedBox(height: 20),
            Text(
              _status,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}