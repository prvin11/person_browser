import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_bloc.dart';
import 'package:person_browser/features/home/presentation/pages/person_browser_page.dart';
import 'package:person_browser/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setUpDependency();
  runApp(const PeopleBrowserApp());
}

class PeopleBrowserApp extends StatelessWidget {
  const PeopleBrowserApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.teal)),
      home: BlocProvider(
        create: (context) => getIt<PersonDataBloc>(),
        child: PersonBrowserPage(),
      ),
    );
  }
}
