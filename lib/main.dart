//Autore: Francesco Barbiero 5iB ITIS Zuccante

import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

//INTESTAZIONE
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inferiormind',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const MyHomePage(title: 'InferiorMind'),
      debugShowCheckedModeBanner: false,
    );
  }
}

//DICHIARAZIONE HOMEPAGE
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

//STATO DELLA PARTITA
class _MyHomePageState extends State<MyHomePage> {
  static const List<Color?> _basicPalette = [
    null,                   // 0, grigio di reset
    Color(0xFFE57373),    // 1, rosso
    Color(0xFF81C784),    // 2, verde
    Color(0xFF64B5F6),    // 3, blu
    Color(0xFFFFF176),    // 4, giallo
  ];
  static final int _colorCount = _basicPalette.length - 1; // 4

  //Preparazione gioco
  static const int maxAttempts = 10; // numero massimo di tentativi

  late List<int> _secretCode;          // codice segreto (4 numeri 1‑4)
  List<int> _guess = [0, 0, 0, 0];      // sequenza selezionata
  int _remainingAttempts = maxAttempts; // contatore dei tentativi

  //
  @override
  void initState() {
    super.initState();
    _resetGame(); // genera il  nuovo codice segreto
  }

  /// Genera il nuovo codice segreto 
  void _resetGame() {
    setState(() {
        final rnd = Random.secure();
        _guess = [0, 0, 0, 0];      // sequenza selezionata
        _remainingAttempts = maxAttempts;
        _secretCode = List.generate(4, (_) => rnd.nextInt(_colorCount) + 1);
        debug: print('Nuovo segreto: $_secretCode');
      });
  }

  /// Cicla il colore di un pulsante
  void _cycleColor(int index) {
    setState(() {
      _guess[index] = (_guess[index] % _colorCount) + 1;
      if (_guess[index] > _colorCount) _guess[index] = 0;
    });
  }

  /// Calcola gli indizi (posizione corretta, colore corretto ma posizione sbagliata)
  Map<String, int> _calcHints() {
    // Copie mutabili per rimuovere i match
    final secretCopy = List<int>.from(_secretCode);
    final guessCopy = List<int>.from(_guess);

    int rightPlace = 0; // colore giusto nella posizione giusta

    // individua i match perfetti
    for (int i = 0; i < 4; i++) {
      if (guessCopy[i] == secretCopy[i]) {
        rightPlace++;
        // Segna come "usato"
        secretCopy[i] = -1;
        guessCopy[i] = -2;
      }
    }

    //colori giusti ma posizione sbagliata
    int rightColorWrongPlace = 0;
    for (int i = 0; i < 4; i++) {
      if (guessCopy[i] > 0) {
        int idx = secretCopy.indexOf(guessCopy[i]);
        if (idx != -1) {
          rightColorWrongPlace++;
          secretCopy[idx] = -1; // rimuoviamo il colore trovato
        }
      }
    }

    return {
      'rightPlace': rightPlace,
      'rightColorWrongPlace': rightColorWrongPlace,
    };
  }

  // Gestisce il click sul bottone “Verifica”.
  void _checkGuess() {
    //verifica che tutti i colori vengano scelti
    if (_guess.contains(0)) {
      _showSnack('Completa tutte le caselle', Colors.orange);
      return;
    }

    //Decrementa i tentativi
    setState(() => _remainingAttempts--);

    //Calcola gli indizi
    final hints = _calcHints();
    final bool win = hints['rightPlace'] == 4;

    //Messaggio risultato
    if (win) {
      _showSnack('Hai indovinato!', Colors.green);

      //Nuova partita subito
      _resetGame();
    } else {

      //Messaggio con i due indizi
      String msg =
          'Posizione giusta: ${hints['rightPlace']}  •  '
          'Colore giusto, posizione sbagliata: ${hints['rightColorWrongPlace']}';
      

      //Se non ci sono più tentativi, termina la partita
      if (_remainingAttempts == 0) {
        msg += '\n Hai finito i tentativi. Il codice era: '
            '${_secretCode.join(' ')}';
        _showSnack(msg, Colors.red);

        //Avvia nuova partita
        _resetGame();
      }else{
        _showSnack(msg,Colors.blue);
      } 
    }

    //Reset dei pulsanti
    setState(() => _guess = [0, 0, 0, 0]);
  }

  //SnackBar generica
  void _showSnack(String msg, Color bg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: bg,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  //INTERFACCIA UTENTE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //Contatore tentativi rimasti
            Text(
              'Tentativi rimasti: $_remainingAttempts',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            //Pulsanti Colorati
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final int colIdx = _guess[i];
                final Color displayColor = colIdx == 0
                    ? Colors.grey[350]!            // grigio di reset
                    : _basicPalette[colIdx]!;      // colore scelto
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: ElevatedButton(
                    onPressed: () => _cycleColor(i),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: displayColor,
                      minimumSize: const Size(60, 60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 4,
                    ),
                    child: const SizedBox.shrink(),
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),

            //Bottone Verifica
            ElevatedButton(
              onPressed: _checkGuess,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo[800],
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                'Verifica',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
