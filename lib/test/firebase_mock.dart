// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:mockito/mockito.dart';
// import 'package:plugin_platform_interface/plugin_platform_interface.dart';
//
// void setupFirebaseMocks() {
//   TestWidgetsFlutterBinding.ensureInitialized();
//
//   // Setup the mock FirebasePlatform
//   final mock = MockFirebaseCore();
//
//   // Create a real FirebaseApp with mock data
//   final fakeApp = FirebaseApp(
//     name: '[DEFAULT]',
//     options: const FirebaseOptions(
//       apiKey: 'mock-api-key',
//       appId: 'mock-app-id',
//       messagingSenderId: 'mock-sender-id',
//       projectId: 'mock-project-id',
//     ),
//   );
//
//   // Mock the initializeApp call to return our fake app
//   when(mock.initializeApp()).thenAnswer((_) async => fakeApp);
//
//   // Set the mock as the Firebase platform
//   Firebase.delegatePackingProperty = mock;
// }
//
// class MockFirebaseCore extends Mock implements FirebasePlatform {}