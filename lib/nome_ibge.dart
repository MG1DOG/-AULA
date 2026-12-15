class NomeIbge {
  final String nome;
  final String localidade;
  final String sexo;
  final int frequenciaTotal;
  final String decadaPico;
  final String idadeEstimada;
  final Map<String, int> porPeriodo;
  bool selecionado;

  NomeIbge({
    required this.nome,
    required this.localidade,
    required this.sexo,
    required this.frequenciaTotal,
    required this.decadaPico,
    required this.idadeEstimada,
    required this.porPeriodo,
    this.selecionado = false,
  });

  // Retorna a quantidade de pessoas na época escolhida na caixinha
  int quantidadeNaEpoca(String periodoEscolhido) {
    if (periodoEscolhido == 'TODOS') return frequenciaTotal;
    return porPeriodo[periodoEscolhido] ?? 0;
  }

  factory NomeIbge.fromJson(Map<String, dynamic> json) {
    int total = 0;
    int maiorFreq = -1;
    String periodoPico = '';
    Map<String, int> mapaPeriodos = {};

    for (var item in json['res']) {
      String periodo = item['periodo'];
      int freq = item['frequencia'];

      mapaPeriodos[periodo] = freq;
      total += freq;

      if (freq > maiorFreq) {
        maiorFreq = freq;
        periodoPico = periodo;
      }
    }

    final anos = RegExp(r'\d{4}')
        .allMatches(periodoPico)
        .map((m) => int.parse(m.group(0)!))
        .toList();

    final anoAtual = DateTime.now().year;
    String textoDecada = periodoPico;
    String textoIdade = 'Não identificada';

    if (anos.length == 2) {
      textoDecada = 'Década de ${anos[0]} (${anos[0]} a ${anos[1] - 1})';
      textoIdade = '${anoAtual - (anos[1] - 1)} a ${anoAtual - anos[0]} anos';
    } else if (anos.length == 1) {
      textoDecada = 'Antes de ${anos[0]}';
      textoIdade = 'Mais de ${anoAtual - anos[0]} anos';
    }

    return NomeIbge(
      nome: json['nome'],
      localidade: json['localidade'],
      sexo: json['sexo'] ?? 'Todos',
      frequenciaTotal: total,
      decadaPico: textoDecada,
      idadeEstimada: textoIdade,
      porPeriodo: mapaPeriodos,
    );
  }
}
