import 'package:project_01/Address.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'SearchCep.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Busca CEP',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Home(title: 'Buscar CEP'),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key, required this.title});

  final String title;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String cep = '';
  Address? endereco;
  String? mensagemErro;
  bool loading = false;

  final cepFormatter = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            campoCep(),
            const SizedBox(height: 20),
            botaoConsultar(),
            const SizedBox(height: 30),
            Expanded(child: exibirResultado()),
          ],
        ),
      ),
    );
  }

  Widget campoCep() {
    return TextFormField(
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        cepFormatter,
      ],
      decoration: InputDecoration(
        labelText: 'Digite o CEP',
        hintText: '00000-000',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: const Icon(Icons.location_on),
      ),
      onChanged: (value) {
        setState(() {
          cep = value;
        });
      },
      onFieldSubmitted: (_) => consultarCep(),
    );
  }

  Widget botaoConsultar() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        onPressed: consultarCep,
        icon: const Icon(Icons.search),
        label: const Text(
          'Consultar CEP',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  Future<void> consultarCep() async {
    setState(() {
      loading = true;
      endereco = null;
      mensagemErro = null;
    });

    try {
      final resultado = await Searchcep.fetchCep(cep);

      setState(() {
        endereco = resultado;
      });
    } catch (e) {
      setState(() {
        mensagemErro = 'CEP não encontrado!';
      });
    }

    setState(() {
      loading = false;
    });
  }

  Widget exibirResultado() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (mensagemErro != null) {
      return Card(
        color: Colors.red.shade100,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(width: 10),
              Text(mensagemErro!),
            ],
          ),
        ),
      );
    }

    if (endereco != null) {
      return Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dados do Endereço',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(),
              info('CEP', endereco!.cep),
              info('Rua', endereco!.logradouro),
              info('Bairro', endereco!.bairro),
              info('Cidade', endereco!.localidade),
              info('UF', endereco!.uf),
            ],
          ),
        ),
      );
    }

    return const Center(
      child: Text('Digite um CEP para pesquisar'),
    );
  }

  Widget info(String titulo, String? valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            '$titulo: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(valor ?? ''),
          ),
        ],
      ),
    );
  }
}