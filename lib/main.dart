import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/phon.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Counter App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HelloWorldPage(),
    );
  }
}

class HelloWorldPage extends StatefulWidget {
  const HelloWorldPage({super.key});

  @override
  State<HelloWorldPage> createState() => _HelloWorldPageState();
}

class _HelloWorldPageState extends State<HelloWorldPage> {
  String text = 'Hello World';
  List<Phon> phons = [];
  bool isLoading = false;
  bool isError = false;

  Future<void> _loadDate() async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    try {
      final respons = await Dio().get('https://api.restful-api.dev/objects');

      final list = (respons.data as List)
          .map<Phon>((e) => Phon.fromJson(e as Map<String, Object?>))
          .toList();

      setState(() {
        phons = list;
      });
    } catch (error) {
      setState(() {
        isError = true;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(text),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Flexible(
            child: ElevatedButton(
              onPressed: _loadDate,
              child: Text('załaduj dane'),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (isError) {
                  return const Center(child: Text('Błąd ładowania'));
                } else if (phons.isEmpty) {
                  return const Center(child: Text('Brak danych'));
                } else {
                  return ListView.builder(
                    itemCount: phons.length,
                    itemBuilder: (_, index) =>
                        Text(phons[index].name ?? phons[index].id),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
