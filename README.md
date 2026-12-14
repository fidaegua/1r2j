# Fila · consulta por voz e texto

Protótipo em Flutter para consultar uma senha de atendimento. Quem não quiser usar o microfone pode escolher **Prefiro digitar**. A consulta usa apenas dois registros fictícios.

| Entrada | Resultado |
| --- | --- |
| A12 ou a-12 | Guichê 3 |
| B20 | Aguarde a chamada |
| Outra senha | Sugestão de exemplos válidos |

## Executar no Chrome

Com o Flutter instalado, rode na raiz do projeto

~~~sh
flutter pub get
flutter test
flutter run -d chrome
~~~

## Como funciona

A [interface](lib/main.dart) recebe texto do teclado ou do reconhecimento de fala em português. A função [reply](lib/reply.dart) normaliza a entrada e consulta uma tabela local. Os [testes](test/reply_test.dart) exercitam essa função sem depender de microfone ou navegador.

A versão de demonstração dispensa chaves de API. O reconhecimento de voz depende do navegador e pode usar serviços externos. Use somente as senhas de exemplo.
