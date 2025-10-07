import 'package:flutter/material.dart';

void main() {
  runApp(const ControlAforoApp());
}

class ControlAforoApp extends StatelessWidget {
  const ControlAforoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo – Ferry Isla Mujeres',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ControlAforoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ControlAforoPage extends StatefulWidget {
  const ControlAforoPage({Key? key}) : super(key: key);

  @override
  State<ControlAforoPage> createState() => _ControlAforoPageState();
}

class _ControlAforoPageState extends State<ControlAforoPage> {
  final TextEditingController _capacidadController = TextEditingController();
  final FocusNode _capacidadFocus = FocusNode();

  int _capacidad = 100;
  int _aforo = 0;
  final List<String> _historial = [];

  @override
  void initState() {
    super.initState();
    _capacidadController.text = _capacidad.toString();
  }

  @override
  void dispose() {
    _capacidadController.dispose();
    _capacidadFocus.dispose();
    super.dispose();
  }

  void _aplicarCapacidad() {
    final text = _capacidadController.text.trim();
    if (text.isEmpty) return;
    final parsed = int.tryParse(text);
    if (parsed == null || parsed <= 0) {
      _showSnack('Introduce un número entero mayor que 0');
      return;
    }
    setState(() {
      _capacidad = parsed;
      if (_aforo > _capacidad) {
        _aforo = _capacidad;
      }
      _historial.add('Capacidad establecida a $_capacidad');
    });
    _capacidadFocus.unfocus();
  }

  void _cambiarAforo(int delta) {
    setState(() {
      final nuevo = _aforo + delta;

      if (nuevo < 0) {
        _showSnack('No se puede bajar de 0');
        return;
      }

      if (nuevo > _capacidad) {
        _showSnack('Capacidad máxima alcanzada');
        return;
      }

      _aforo = nuevo;
      final textoAccion = delta > 0
          ? 'Entraron +$delta'
          : 'Salieron ${delta.abs()}';
      _historial.add('$textoAccion → Aforo: $_aforo/$_capacidad');
    });
  }

  void _reiniciar() {
    setState(() {
      _aforo = 0;
      _historial.add('Reinicio del aforo → Aforo: 0/$_capacidad');
    });
  }

  double get _porcentaje => _capacidad == 0 ? 0 : (_aforo / _capacidad);

  Color _colorSemaforo() {
    final p = _porcentaje * 100;
    if (p < 60) return Colors.green;
    if (p < 90) return Colors.amber;
    return Colors.red;
  }

  Color _colorParaNivel(String nivel) {
    final colorActivo = _colorSemaforo();
    switch (nivel) {
      case 'verde':
        return colorActivo == Colors.green
            ? Colors.green
            : Colors.grey.shade300;
      case 'amarillo':
        return colorActivo == Colors.amber
            ? Colors.amber
            : Colors.grey.shade300;
      case 'rojo':
        return colorActivo == Colors.red ? Colors.red : Colors.grey.shade300;
      default:
        return Colors.grey.shade300;
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Aforo – Ferry Isla Mujeres'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  color: Colors.grey[100],
                  child: Image.network(
                    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1000&q=80',
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 120,
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 120,
                        color: Colors.blue[50],
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.directions_boat,
                              size: 50,
                              color: Colors.blue,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Ferry Isla Mujeres',
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _capacidadController,
                      focusNode: _capacidadFocus,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Capacidad máxima',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _aplicarCapacidad,
                      child: const Text('Aplicar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aforo: $_aforo / $_capacidad',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${(_porcentaje * 100).toStringAsFixed(1)}%'),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: _porcentaje,
                              backgroundColor: Colors.grey[300],
                              color: _colorSemaforo(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      Container(
                        width: 50,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _colorParaNivel('verde'),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _colorParaNivel('amarillo'),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _colorParaNivel('rojo'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildBotonControl('+1', () => _cambiarAforo(1)),
                      _buildBotonControl('+2', () => _cambiarAforo(2)),
                      _buildBotonControl('+5', () => _cambiarAforo(5)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildBotonControl('-1', () => _cambiarAforo(-1)),
                      _buildBotonControl('-5', () => _cambiarAforo(-5)),
                      _buildBotonReiniciar('Reiniciar', _reiniciar),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text(
                'Historial de eventos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: _historial.isEmpty
                    ? const Center(child: Text('No hay eventos registrados'))
                    : ListView.builder(
                        itemCount: _historial.length,
                        itemBuilder: (context, index) {
                          final reverseIndex = _historial.length - 1 - index;
                          final evento = _historial[reverseIndex];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                color: Colors.blue.shade50,
                                child: Text(evento),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBotonControl(String texto, VoidCallback onPressed) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 45,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(texto, style: const TextStyle(fontSize: 14)),
        ),
      ),
    );
  }

  Widget _buildBotonReiniciar(String texto, VoidCallback onPressed) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        height: 45,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(texto, style: const TextStyle(fontSize: 14)),
        ),
      ),
    );
  }
}
