// Importações
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Modelo para a Resposta do Pokémon
class Pokemon {
  final String name;
  final int weight;
  final String imageUrl;

  Pokemon({required this.name, required this.weight, required this.imageUrl});

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      name: json['name'],
      weight: json['weight'],
      imageUrl: json['sprites']['front_default'],
    );
  }
}

// Função para consumir a API
Future<Pokemon?> fetchPokemon(String name) async {
  final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$name');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return Pokemon.fromJson(data);
  } else if (response.statusCode == 404) {
    return null; // Pokémon não encontrado
  } else {
    throw Exception('Erro ao carregar os dados do Pokémon');
  }
}

void main() {
  runApp(const MyApp());
}

// Widget Principal (UI)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PokeAPI Search',
      home: PokemonSearchScreen(),
    );
  }
}

// Tela de Pesquisa de Pokémon
class PokemonSearchScreen extends StatefulWidget {
  @override
  _PokemonSearchScreenState createState() => _PokemonSearchScreenState();
}

class _PokemonSearchScreenState extends State<PokemonSearchScreen> {
  final _controller = TextEditingController();
  Pokemon? _pokemon;
  String? _errorMessage;
  bool _isLoading = false;

  void _searchPokemon() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null; // Resetando erros
    });

    try {
      final pokemon = await fetchPokemon(_controller.text.toLowerCase());
      setState(() {
        _pokemon = pokemon;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar Pokémon.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar Pokémon'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Campo de texto para o nome do Pokémon
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Nome do Pokémon',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _searchPokemon(),
            ),
            const SizedBox(height: 16),

            // Botão de Pesquisa
            ElevatedButton(
              onPressed: _isLoading ? null : _searchPokemon,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Procurar'),
            ),

            const SizedBox(height: 16),

            // Exibição dos Dados do Pokémon
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ] else if (_pokemon != null) ...[
              Text(
                'Nome: ${_pokemon!.name}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Peso: ${_pokemon!.weight}'),
              const SizedBox(height: 8),
              Image.network(_pokemon!.imageUrl),
            ] else if (!_isLoading) ...[
              const Text('Insira o nome do Pokémon para pesquisar.'),
            ],
          ],
        ),
      ),
    );
  }
}
