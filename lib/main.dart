import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';

void main() {
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'OSC VRChat', home: const TelaPrincipal());
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final TextEditingController _controlador = TextEditingController();

  Future<void> _enviarTexto() async {
    final texto = _controlador.text.trim();
    if (texto.isEmpty) return;

    final destino = InternetAddress("127.0.0.1");
    const porta = 9000;

    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    final mensagem = _montarMensagemChatbox(texto, enviar: true, limpar: true);

    socket.send(mensagem, destino, porta);
    socket.close();

    _controlador.clear();
    await enviarTyping(false);
  }

  Uint8List _montarMensagemChatbox(
    String texto, {
    bool enviar = true,
    bool limpar = true,
  }) {
    final bytes = BytesBuilder();

    // Endereço OSC
    bytes.add(_oscPad(utf8.encode("/chatbox/input")));

    // Tipos fixos: string + bool + bool
    final tipos = ",s${enviar ? 'T' : 'F'}${limpar ? 'T' : 'F'}";
    bytes.add(_oscPad(utf8.encode(tipos)));

    // Argumento 1: a string
    bytes.add(_oscPad(utf8.encode(texto)));

    // Argumentos 2 e 3 (bools) não têm payload
    return bytes.toBytes();
  }

  List<int> _oscPad(List<int> data) {
    // Garantir que sempre haja pelo menos um \0 no fim
    final withNull = [...data, 0];

    // Aplicar padding até múltiplo de 4
    final pad = (4 - (withNull.length % 4)) % 4;
    return [...withNull, ...List.filled(pad, 0)];
  }

  Future<void> enviarTyping(bool ativo) async {
    final destino = InternetAddress("127.0.0.1");
    const porta = 9000;

    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    final bytes = BytesBuilder();

    bytes.add(_oscPad(utf8.encode("/chatbox/typing")));

    bytes.add(_oscPad(utf8.encode(",${ativo ? 'T' : 'F'}")));

    socket.send(bytes.toBytes(), destino, porta);
    socket.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Teclado de VRChato")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onSubmitted: (_) => _enviarTexto(),
              onChanged: (_) => enviarTyping(true),
              controller: _controlador,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Mensagem",
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _enviarTexto, child: const Text("OK")),
          ],
        ),
      ),
    );
  }
}
