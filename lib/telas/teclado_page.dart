import 'dart:ui';

import 'package:controle_de_vrchato/store/store_vrchato.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class TecladoPage extends StatefulWidget {
  const TecladoPage({super.key});

  @override
  State<TecladoPage> createState() => _TecladoPageState();
}

class _TecladoPageState extends State<TecladoPage> {
  final store = storeVrchato;

  @override
  Widget build(BuildContext context) {
    final foco = store.foco;
    return Scaffold(
      headers: [
        AppBar(title: const Text("Teclado de VRChato")),
      ],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              //   width: 200,
              child: Row(
                children: [
                  Flexible(
                    // flex: 1,
                    child: TextField(
                      autofocus: true,
                      focusNode: foco,
                      onSubmitted: (_) => store.enviarTexto(null),
                      onChanged: (_) => store.statusDigitando(true),
                      controller: store.controladorMensagem,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Button.outline(
                    onPressed: () {
                      store.enviarTexto(null);
                      foco.requestFocus();
                    },
                    child: const Text("OK"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: ListenableBuilder(
                listenable: store,
                builder: (context, child) {
                  return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        state: store.enviarMensagemDiretamente
                            ? CheckboxState.checked
                            : CheckboxState.unchecked,

                        // value: ,
                        trailing: Text('Enviar mensagem diretamente'),
                        onChanged: (_) =>
                            store.alternarEnviarMensagemDiretamente(),
                      ),
                      const SizedBox(height: 12),

                      Checkbox(
                        state: store.manterTextoDepoisDeEnviar
                            ? CheckboxState.checked
                            : CheckboxState.unchecked,
                        trailing: Text('Manter texto depois de enviar'),
                        onChanged: (_) =>
                            store.alternarManterTextoDepoisDeEnviar(),
                      ),
                      Expanded(
                        child: ScrollConfiguration(
                          behavior: ScrollBehavior().copyWith(
                            dragDevices: {PointerDeviceKind.mouse},
                          ),
                          child: ListView.builder(
                            itemCount: store.mensagens.length,
                            itemBuilder: (context, index) {
                              final mensagem = store.mensagens[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Card(
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    alignment: WrapAlignment.spaceBetween,
                                    children: [
                                      Text(mensagem),

                                      Wrap(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.edit),
                                            variance: ButtonVariance.text,
                                            onPressed: () =>
                                                store.editarMensagem(mensagem),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.send),
                                            variance: ButtonVariance.text,
                                            onPressed: () =>
                                                store.enviarTexto(mensagem),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
