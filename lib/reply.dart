String reply(String input) {
  final ticket = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  const queue = {'A12': 'Guichê 3', 'B20': 'Aguarde a chamada'};
  final status = queue[ticket];
  return status == null
      ? 'Senha desconhecida. Experimente A12 ou B20.'
      : 'Senha $ticket. $status.';
}
