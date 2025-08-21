import 'package:controle_de_vrchato/store/store_vrchato.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'telas/configuracoes_page.dart';
import 'telas/controles_page.dart';
import 'telas/teclado_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await storeVrchato.inicializar();
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadcnApp(
      theme: ThemeData(colorScheme: ColorSchemes.darkDefaultColor, radius: 0.5),
      title: 'OSC VRChat',
      home: const TelaPrincipal(),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int selected = 0;

  Widget content() {
    switch (selected) {
      case 0:
        return TecladoPage();
      case 1:
        return ControlesPage();
      case 2:
        return ConfiguracoesPage();
      default:
        return Center(child: Text('Error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      footers: [
        const Divider(),
        NavigationBar(
          alignment: NavigationBarAlignment.center,
          labelType: NavigationLabelType.none,
          expanded: false,
          expands: false,
          onSelected: (index) {
            setState(() {
              selected = index;
            });
          },
          index: selected,
          children: [
            buildButton('Teclado', BootstrapIcons.keyboard),
            buildButton('Controles', BootstrapIcons.controller),
            buildButton('Configurações', BootstrapIcons.gear),
            // buildButton('Profile', BootstrapIcons.person),
          ],
        ),
      ],
      child: content(),
    );
  }

  NavigationItem buildButton(String label, IconData icon) {
    return NavigationItem(
      label: Text(label),
      child: Icon(icon),
    );
  }
}
