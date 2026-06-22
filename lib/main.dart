
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SensorDataProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// =========================
// Simulador de Datos del ESP32
// =========================
class SensorData {
  final double weight;
  final double loadCellVoltage;
  final double angle;
  final double potVoltage;

  SensorData({
    this.weight = 0.0,
    this.loadCellVoltage = 0.0,
    this.angle = 0.0,
    this.potVoltage = 0.0,
  });
}

class SensorDataProvider with ChangeNotifier {
  SensorData _sensorData = SensorData();
  late Timer _timer;
  final Random _random = Random();

  SensorData get sensorData => _sensorData;

  SensorDataProvider() {
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _generateNewData();
    });
  }

  void _generateNewData() {
    // Simula el voltaje de la celda de carga (0.3V a 3.1V)
    final newLoadCellVoltage = 0.3 + _random.nextDouble() * 2.8;
    // Simula el peso basado en el voltaje (interpolación simple)
    final newWeight = ((newLoadCellVoltage - 0.3) / 2.8) * 1000;

    // Simula el voltaje del potenciómetro (0V a 3.3V)
    final newPotVoltage = _random.nextDouble() * 3.3;
    // Simula el ángulo basado en el voltaje
    final newAngle = (newPotVoltage / 3.3) * 310;

    _sensorData = SensorData(
      weight: newWeight,
      loadCellVoltage: newLoadCellVoltage,
      angle: newAngle,
      potVoltage: newPotVoltage,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}


// =========================
// Gestión del Tema (Claro/Oscuro)
// =========================
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

// =========================
// Aplicación Principal
// =========================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Monitor de Sensores ESP32',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const MyHomePage(),
        );
      },
    );
  }
}

// =========================
// Pantalla Principal
// =========================
class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Panel de Monitoreo', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Cambiar Tema',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<SensorDataProvider>(
          builder: (context, dataProvider, child) {
            final data = dataProvider.sensorData;
            return ListView(
              children: [
                SensorCard(
                  icon: Icons.scale,
                  title: 'Celda de Carga',
                  primaryValue: '${data.weight.toStringAsFixed(1)} g',
                  secondaryValue: '${data.loadCellVoltage.toStringAsFixed(2)} V',
                  primaryLabel: 'Peso',
                  secondaryLabel: 'Voltaje',
                ),
                const SizedBox(height: 16),
                SensorCard(
                  icon: Icons.rotate_right,
                  title: 'Potenciómetro',
                  primaryValue: '${data.angle.toStringAsFixed(1)}°',
                  secondaryValue: '${data.potVoltage.toStringAsFixed(2)} V',
                  primaryLabel: 'Ángulo',
                  secondaryLabel: 'Voltaje',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


// =========================
// Widget de Tarjeta de Sensor
// =========================
class SensorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String primaryValue;
  final String secondaryValue;
  final String primaryLabel;
  final String secondaryLabel;

  const SensorCard({
    super.key,
    required this.icon,
    required this.title,
    required this.primaryValue,
    required this.secondaryValue,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 32, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                DataDisplay(label: primaryLabel, value: primaryValue),
                DataDisplay(label: secondaryLabel, value: secondaryValue),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =========================
// Widget para Mostrar Datos
// =========================
class DataDisplay extends StatelessWidget {
  final String label;
  final String value;

  const DataDisplay({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}


// =========================
// Tema de la Aplicación
// =========================
class AppTheme {
  static final Color _primaryColor = Colors.indigo.shade400;

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _primaryColor, brightness: Brightness.light),
    textTheme: GoogleFonts.poppinsTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: _primaryColor,
      foregroundColor: Colors.white,
    ),
    cardTheme: const CardThemeData(
      clipBehavior: Clip.antiAlias,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _primaryColor, brightness: Brightness.dark),
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
     cardTheme: const CardThemeData(
      clipBehavior: Clip.antiAlias,
    ),
  );
}
