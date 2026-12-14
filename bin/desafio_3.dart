import 'package:desafio_3/desafio_3.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();
  await Menu(gerenciador).executar();
}
