import 'package:flutter/material.dart';
import 'package:calculadora/theme/app_theme.dart';
// Lee expresiones como '7+2' y calcula su resultado
import 'package:math_expressions/math_expressions.dart' hide Stack;

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {

  // Variable para mostrar los numeros
  String pantalla = '0';

  // Metodo para introducir numeros
  void pulsarNumero(String numero) {
    setState(() {
      if (pantalla == '0') {
        // Si la pantalla está en cero, la tecla '00' deja un solo cero
        if (numero == '00') {
          pantalla = '0';
        } else {
          pantalla = numero;
        }
      } else {
        // Une el texto de la tecla a lo que ya hay en pantalla
        pantalla += numero;
      }
    });
  }

  // Devuelve dónde empieza el número que se está escribiendo
  int buscarInicioNumero() {
  int inicioNumero = 0;

  for (int i = 0; i < pantalla.length; i++) {
    if (esOperador(pantalla[i])) {
      inicioNumero = i + 1;
    }
  }
  return inicioNumero;
}

  void pulsarComa() {
    final inicioNumero = buscarInicioNumero();
      final numeroActual = pantalla.substring(inicioNumero);
      // Cada número de la cuenta puede tener una coma decimal
      if (numeroActual.contains(',')){
        return;
      }
      setState((){
        // Después de un operador, empieza el decimal con '0,'
        if (numeroActual.isEmpty){
          pantalla += '0,';
        } else {
          pantalla += ',';
        }
      });
  }

  // Convierte el último número de la cuenta dividiéndolo entre 100
  void pulsarPorcentaje() {
  final inicioNumero = buscarInicioNumero();
  final textoNumero = pantalla.substring(inicioNumero);
  // Dart lee los decimales con punto
  final numero = double.tryParse(textoNumero.replaceAll(',', '.'));

  // Espera si el último número está incompleto
  if (numero == null || textoNumero.endsWith(',')) {
    return;
  }

  String porcentaje = (numero / 100).toString();

  // Quita el '.0' de los resultados enteros
  if (porcentaje.endsWith('.0')) {
    porcentaje = porcentaje.substring(0, porcentaje.length - 2);
  }

  setState(() {
    // Conserva la parte anterior de la cuenta, como '200x'
    final parteAnterior = pantalla.substring(0, inicioNumero);
    pantalla = parteAnterior + porcentaje.replaceAll('.', ',');
  });
}

  // Comprueba si la tecla es uno de los cuatro signos de operación
  bool esOperador(String texto) {
    return const ['+', '-', 'x', '÷'].contains(texto);
  }

  void pulsarOperacion(String operador) {
    final ultimoCaracter = pantalla[pantalla.length - 1];
    // Espera un dígito si la pantalla acaba en un signo o en una coma
    if (esOperador(ultimoCaracter) || ultimoCaracter == ',') {
    return;
}
    // Añade el signo al texto y actualiza la pantalla
    setState(() {
      pantalla = pantalla + operador;
    });
  }

  void calcularResultado() {
    final ultimoCaracter = pantalla[pantalla.length - 1];
    // Espera a que el usuario termine de escribir la cuenta
    if (esOperador(ultimoCaracter) || ultimoCaracter == ',') {
      return;
    }
    // Traduce los signos y la coma al formato de math_expressions
    String cuenta = pantalla.replaceAll('x', '*');
    cuenta = cuenta.replaceAll('÷', '/');
    cuenta = cuenta.replaceAll(',', '.');
    final expresion = GrammarParser().parse(cuenta);
    // Calcula usando un contexto vacío porque la cuenta solo tiene números
    final resultado = RealEvaluator(ContextModel()).evaluate(expresion);
    setState(() {
    if (!resultado.isFinite) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Operación no válida')),
      );
      return;
    }
      // Convierte el resultado en texto para mostrarlo
      pantalla = resultado.toString();
      // Quita el '.0' final para mostrar un entero
      if (pantalla.endsWith('.0')) {
        pantalla = pantalla.substring(0, pantalla.length - 2);
      }
      // Muestra el resultado con coma decimal
      pantalla = pantalla.replaceAll('.', ',');
    });
  }

  // AC vuelve a cero para empezar otra cuenta
  void borrarTodo() {
    setState(() {
      pantalla = '0';
    });
  }

  // Quita el último carácter y vuelve a cero si era el único
  void borrarUltimo(){
    setState(() {
      if (pantalla.length > 1){
        pantalla = pantalla.substring(0, pantalla.length -1);
      } else {
        pantalla = '0';
      }
    });
  }

  // Metodo para crear los botones
  Widget botonVice(String texto, {bool rosa = false, IconData? icono}) {
    final colorNeon = rosa
        ? const Color(0xFFFF2FA8)
        : const Color(0xFF20D6FF);

    return ElevatedButton(
     // El texto de la tecla decide qué método se ejecuta al pulsarla
     onPressed: () {
      if (texto == 'AC') {
        borrarTodo();
      } else if (texto == 'borrar') {
        borrarUltimo();
      } else if (texto == '=') {
        calcularResultado();
      } else if (texto == '%'){
        pulsarPorcentaje();
      } else if (texto == ',') {
        pulsarComa();
      } else if (esOperador(texto)) {
        pulsarOperacion(texto);
      } else if (int.tryParse(texto) != null) {
        // Envía el texto original para conservar teclas como '00'
        pulsarNumero(texto);
      }
    },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1C1F4A),
        foregroundColor: Colors.white,
        fixedSize: const Size(70, 70),
        padding: EdgeInsets.zero,
        shape: CircleBorder(
          side: BorderSide(color: colorNeon, width: 2),
        ),
        shadowColor: colorNeon,
        elevation: 8,
        textStyle: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      child: icono != null ? Icon(icono) : Text(texto),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.fondo,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/fondo_vice_calc.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Image.asset(
                'assets/images/logo_vice_calc.png',
                width: 230,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 80),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [

                // Pantalla de resultados
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      pantalla,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 55,
                      ),
                    ),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    botonVice('AC', rosa: true),
                    botonVice('%'),
                    botonVice('borrar', icono: Icons.backspace_rounded),
                    botonVice('÷'),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    botonVice('7'),
                    botonVice('8'),
                    botonVice('9'),
                    botonVice('x'),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    botonVice('4'),
                    botonVice('5'),
                    botonVice('6'),
                    botonVice('-'),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    botonVice('1'),
                    botonVice('2'),
                    botonVice('3'),
                    botonVice('+'),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    botonVice('00'),
                    botonVice('0'),
                    botonVice(','),
                    botonVice('=', rosa: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
