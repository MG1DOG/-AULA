import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'nome_ibge.dart';

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  List<NomeIbge> nomes = [];
  bool carregando = false;
  String epocaSelecionada = 'TODOS';
  final controller = TextEditingController();

  // Opções da caixinha de data/época conforme os períodos da API do IBGE
  final Map<String, String> epocas = {
    'TODOS': 'Todas as épocas (Total geral)',
    '1930[': 'Antes de 1930',
    '[1930,1940[': 'Década de 1930 (1930 a 1939)',
    '[1940,1950[': 'Década de 1940 (1940 a 1949)',
    '[1950,1960[': 'Década de 1950 (1950 a 1959)',
    '[1960,1970[': 'Década de 1960 (1960 a 1969)',
    '[1970,1980[': 'Década de 1970 (1970 a 1979)',
    '[1980,1990[': 'Década de 1980 (1980 a 1989)',
    '[1990,2000[': 'Década de 1990 (1990 a 1999)',
    '[2000,2010[': 'Década de 2000 (2000 a 2009)',
  };

  Future<void> obterNomes() async {
    final nome = controller.text.trim().toLowerCase();
    if (nome.isEmpty) return;

    setState(() => carregando = true);

    // Variável {nome} preenchida na URL da API do IBGE
    final url = 'https://servicodados.ibge.gov.br/api/v2/censos/nomes/${nome}';
    final resposta = await http.get(Uri.parse(url));

    if (resposta.statusCode == 200) {
      final List dados = jsonDecode(resposta.body);

      if (dados.isEmpty) {
        mostrarAviso('Nome não encontrado no IBGE.');
      } else {
        final novos = dados.map((item) => NomeIbge.fromJson(item)).toList();
        setState(() {
          nomes.removeWhere((n) => novos.any((novo) => novo.nome == n.nome));
          nomes.insertAll(0, novos);
          controller.clear();
        });
      }
    }
    setState(() => carregando = false);
  }

  Future<void> salvarNoSupabase() async {
    final selecionados = nomes.where((n) => n.selecionado).toList();
    if (selecionados.isEmpty) {
      mostrarAviso('Marque pelo menos um nome para enviar.');
      return;
    }

    final nomeEpoca = epocas[epocaSelecionada]!;
    final texto = selecionados
        .map(
          (n) =>
              'Nome: ${n.nome} (${n.localidade}) | Época ($nomeEpoca): ${n.quantidadeNaEpoca(epocaSelecionada)} pessoas | '
              'Pico: ${n.decadaPico} | Idade estimada: ${n.idadeEstimada}',
        )
        .join('\n');

    final bytes = Uint8List.fromList(utf8.encode(texto));
    final nomeArquivo =
        'relatorio_ibge_${DateTime.now().millisecondsSinceEpoch}.txt';

    final caminhoArquivo = 'dados_nomes/$nomeArquivo';
    await Supabase.instance.client.storage
        .from('relatorios_nomes')
        .uploadBinary(caminhoArquivo, bytes);

    mostrarAviso('Salvo no Supabase: dados_nomes/$caminhoArquivo');
  }

  void mostrarAviso(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nomes IBGE')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Caixinha para escolher a data/época
            DropdownButtonFormField<String>(
              value: epocaSelecionada,
              decoration: const InputDecoration(
                labelText: 'Escolha a época / década',
                border: OutlineInputBorder(),
              ),
              items: epocas.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: (valor) => setState(() => epocaSelecionada = valor!),
            ),
            const SizedBox(height: 10),

            // Campo para digitar o nome e buscar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => obterNomes(),
                    decoration: const InputDecoration(
                      labelText: 'Digite um nome',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: obterNomes,
                  child: const Text('Buscar'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lista de resultados
            Expanded(
              child: carregando
                  ? const Center(child: CircularProgressIndicator())
                  : nomes.isEmpty
                  ? const Center(
                      child: Text('Escolha a época e pesquise um nome.'),
                    )
                  : ListView.builder(
                      itemCount: nomes.length,
                      itemBuilder: (context, index) {
                        final item = nomes[index];
                        final qtdEpoca = item.quantidadeNaEpoca(
                          epocaSelecionada,
                        );
                        return Card(
                          child: CheckboxListTile(
                            value: item.selecionado,
                            title: Text(
                              '${item.nome} (${item.localidade}) — $qtdEpoca pessoas',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Filtro: ${epocas[epocaSelecionada]}\n'
                              'Maior pico: ${item.decadaPico} (Idade: ${item.idadeEstimada})',
                            ),
                            onChanged: (valor) =>
                                setState(() => item.selecionado = valor!),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: salvarNoSupabase,
              child: const Text('Enviar Selecionados ao Supabase'),
            ),
          ],
        ),
      ),
    );
  }
}
