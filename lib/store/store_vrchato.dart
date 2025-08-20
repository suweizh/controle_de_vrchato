import 'dart:convert';

import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'dart:io';
import 'dart:typed_data';

class StoreVrchato extends ChangeNotifier {
  String endereco = '127.0.0.1';
  int porta = 9000;
  bool enviarMensagemDiretamente = true;
  final mensagens = [];
  final TextEditingController controlador = TextEditingController();
  final foco = FocusNode();
  bool manterTextoDepoisDeEnviar = false;
  void editarMensagem(String mensagem) {
    controlador.text = mensagem;
    foco.requestFocus();
  }

  void enviarTexto(String? mensagem) async {
    final texto = mensagem ?? controlador.text;

    adirMensagem(texto);
    enviarMensagem("/chatbox/input", [
      texto,
      enviarMensagemDiretamente,
    ]);
    statusDigitando(false);
    if (!manterTextoDepoisDeEnviar) {
      controlador.clear();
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
    notifyListeners();
  }

  void alternarManterTextoDepoisDeEnviar() {
    manterTextoDepoisDeEnviar = !manterTextoDepoisDeEnviar;
    notifyListeners();
  }

  /// Método genérico de envio OSC
  Future<void> enviarMensagem(String caminho, List<dynamic> argumentos) async {
    final destino = InternetAddress(endereco);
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
