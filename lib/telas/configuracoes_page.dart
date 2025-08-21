import 'package:controle_de_vrchato/store/store_vrchato.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  @override
  Widget build(BuildContext context) {
    final store = storeVrchato;
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return Scaffold(
          headers: [
            AppBar(title: const Text("Configurações de VRChato")),
          ],
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RadioGroup<bool>(
                  value: store.usarIpLocal,
                  onChanged: (b) => store.alternarIpLocal(b),
                  child: Column(
					spacing: 15,
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      RadioItem(
                        value: true,
                        trailing: Text('Usar IP local (PC)'),
                      ),
                      RadioItem(
                        value: false,
                        trailing: Text('Digitar IP (Android)'),
                      ),
                      SizedBox(
                        width: 180,
                        child: TextField(
							controller: store.controladorIp,
							onChanged: (value) => store.guardarIp(value),
                          enabled: !store.usarIpLocal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
