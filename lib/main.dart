import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Application name
      title: 'Flutter Hello World',
      // Application theme data, you can set the colors for the application as
      // you want
      theme: ThemeData(
        // useMaterial3: false,
        primarySwatch: Colors.blue,
      ),
      // A widget which will be started on application startup
      home: MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  Future<void> chamarApi() async {
    final textao =
        await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/pikachu'));
    if (textao.statusCode == 200) {
      final dados = jsonDecode(textao.body);
      print(dados);
    } else {
      print(textao.statusCode);
    }
  }

  final String title;
  const MyHomePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // The title text which will be shown on the action bar
        title: Text(title),
      ),
      body: Center(
          child: ElevatedButton(
        child: Text("Carregar"),
        onPressed: chamarApi,
      )),
    );
  }
}
