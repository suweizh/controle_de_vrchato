import 'dart:convert';

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

class StoreVrchato extends ChangeNotifier {
  late String endereco;
  int porta = 9000;
  final mensagens = [];
  final TextEditingController controladorMensagem = TextEditingController();
  final TextEditingController controladorIp = TextEditingController();
  final foco = FocusNode();
  late bool enviarMensagemDiretamente;
  late bool manterTextoDepoisDeEnviar;
  late bool usarIpLocal;
  late final SharedPreferences prefs;

  StoreVrchato();

  Future<void> inicializar() async {
    prefs = await SharedPreferences.getInstance();
    controladorIp.text = prefs.getString('ip') ?? '127.0.0.1';
    enviarMensagemDiretamente =
        prefs.getBool('enviarMensagemDiretamente') ?? true;
    manterTextoDepoisDeEnviar =
        prefs.getBool('manterTextoDepoisDeEnviar') ?? false;
    usarIpLocal = prefs.getBool('usarIpLocal') ?? true;
  }

  void alternarIpLocal(bool b) {
    usarIpLocal = b;
    prefs.setBool('usarIpLocal', b);
    notifyListeners();
  }

  void editarMensagem(String mensagem) {
    controladorMensagem.text = mensagem;
    foco.requestFocus();
  }

  void enviarTexto(String? mensagem) async {
    final texto = mensagem ?? controladorMensagem.text;

    adirMensagem(texto);
    enviarMensagem("/chatbox/input", [
      texto,
      enviarMensagemDiretamente,
    ]);
    statusDigitando(false);
    if (!manterTextoDepoisDeEnviar) {
      controladorMensagem.clear();
    }
  }

  void adirMensagem(String mensagem) {
    mensagens.insert(0, mensagem);
    notifyListeners();
  }

  void statusDigitando(bool b) {
    enviarMensagem("/chatbox/typing", [b]);
  }

  void alternarEnviarMensagemDiretamente() {
    enviarMensagemDiretamente = !enviarMensagemDiretamente;
    prefs.setBool('enviarMensagemDiretamente', enviarMensagemDiretamente);
    notifyListeners();
  }

  void alternarManterTextoDepoisDeEnviar() {
    manterTextoDepoisDeEnviar = !manterTextoDepoisDeEnviar;
    prefs.setBool('manterTextoDepoisDeEnviar', manterTextoDepoisDeEnviar);

    notifyListeners();
  }

  void guardarIp(String ip) {
    prefs.setString('ip', ip);
  }

  /// Método genérico de envio OSC
  Future<void> enviarMensagem(String caminho, List<dynamic> argumentos) async {
    final destino = InternetAddress(
      usarIpLocal ? '127.0.0.1' : controladorIp.text,
    );
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    final mensagem = _montarMensagem(caminho, argumentos);

    socket.send(mensagem, destino, porta);
    socket.close();
  }

  Uint8List _montarMensagem(String caminho, List<dynamic> args) {
    final bytes = BytesBuilder();

    // Endereço OSC
    bytes.add(_oscPad(utf8.encode(caminho)));

    // Tipos
    final tipos = StringBuffer(',');
    for (var arg in args) {
      if (arg is int) {
        tipos.write('i');
      } else if (arg is double) {
        tipos.write('f');
      } else if (arg is bool) {
        tipos.write(arg ? 'T' : 'F');
      } else {
        tipos.write('s');
      } // default string
    }
    bytes.add(_oscPad(utf8.encode(tipos.toString())));

    // Payload
    for (var arg in args) {
      if (arg is int) {
        final b = ByteData(4)..setInt32(0, arg, Endian.big);
        bytes.add(b.buffer.asUint8List());
      } else if (arg is double) {
        final b = ByteData(4)..setFloat32(0, arg, Endian.big);
        bytes.add(b.buffer.asUint8List());
      } else if (arg is String) {
        bytes.add(_oscPad(utf8.encode(arg)));
      }
      // bools não têm payload extra no padrão OSC
    }

    return bytes.toBytes();
  }

  List<int> _oscPad(List<int> data) {
    final withNull = [...data, 0];
    final pad = (4 - (withNull.length % 4)) % 4;
    return [...withNull, ...List.filled(pad, 0)];
  }
}

final storeVrchato = StoreVrchato();
