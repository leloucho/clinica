import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Modelos simplificados
class Paciente {
  final String pacDni;
  final String pacNombre;
  final String pacApellidoPaterno;
  final String pacApellidoMaterno;
  final String pacDireccion;
  final String pacTelefono;

  const Paciente({
    required this.pacDni,
    required this.pacNombre,
    required this.pacApellidoPaterno,
    required this.pacApellidoMaterno,
    required this.pacDireccion,
    required this.pacTelefono,
  });

  String get nombreCompleto => '$pacNombre $pacApellidoPaterno $pacApellidoMaterno';

  Map<String, dynamic> toJson() => {
    'pacDni': pacDni,
    'pacNombre': pacNombre,
    'pacApellidoPaterno': pacApellidoPaterno,
    'pacApellidoMaterno': pacApellidoMaterno,
    'pacDireccion': pacDireccion,
    'pacTelefono': pacTelefono,
  };

  factory Paciente.fromJson(Map<String, dynamic> json) => Paciente(
    pacDni: json['pacDni'],
    pacNombre: json['pacNombre'],
    pacApellidoPaterno: json['pacApellidoPaterno'],
    pacApellidoMaterno: json['pacApellidoMaterno'],
    pacDireccion: json['pacDireccion'],
    pacTelefono: json['pacTelefono'],
  );
}

class Medico {
  final String medCmp;
  final String medNombre;
  final String medApellidos;
  final String espeNombre;

  const Medico({
    required this.medCmp,
    required this.medNombre,
    required this.medApellidos,
    required this.espeNombre,
  });

  String get nombreCompleto => '$medNombre $medApellidos';

  Map<String, dynamic> toJson() => {
    'medCmp': medCmp,
    'medNombre': medNombre,
    'medApellidos': medApellidos,
    'espeNombre': espeNombre,
  };

  factory Medico.fromJson(Map<String, dynamic> json) => Medico(
    medCmp: json['medCmp'],
    medNombre: json['medNombre'],
    medApellidos: json['medApellidos'],
    espeNombre: json['espeNombre'],
  );
}

class HistoriaClinica {
  final int? histId;
  final Paciente paciente;
  final Medico medico;
  final DateTime histFechaAtencion;
  final String histDiagnostico;
  final String histAnalisis;
  final String histTratamiento;

  const HistoriaClinica({
    this.histId,
    required this.paciente,
    required this.medico,
    required this.histFechaAtencion,
    required this.histDiagnostico,
    required this.histAnalisis,
    required this.histTratamiento,
  });

  Map<String, dynamic> toJson() => {
    if (histId != null) 'histId': histId,
    'paciente': paciente.toJson(),
    'medico': medico.toJson(),
    'histFechaAtencion': histFechaAtencion.toIso8601String().split('T')[0],
    'histDiagnostico': histDiagnostico,
    'histAnalisis': histAnalisis,
    'histTratamiento': histTratamiento,
  };

  // JSON para crear en el backend (HistoriaClinicaRequest)
  Map<String, dynamic> toCreateJson() => {
    'pacDni': paciente.pacDni,
    'medCmp': medico.medCmp,
    'histFechaAtencion': histFechaAtencion.toIso8601String().split('T')[0],
    'histDiagnostico': histDiagnostico,
    'histAnalisis': histAnalisis,
    'histTratamiento': histTratamiento,
  };

  factory HistoriaClinica.fromJson(Map<String, dynamic> json) => HistoriaClinica(
    histId: json['histId'],
    paciente: Paciente.fromJson(json['paciente']),
    medico: Medico.fromJson(json['medico']),
    histFechaAtencion: DateTime.parse(json['histFechaAtencion']),
    histDiagnostico: json['histDiagnostico'],
    histAnalisis: json['histAnalisis'],
    histTratamiento: json['histTratamiento'],
  );
}

// API Service
class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1';
  final http.Client client = http.Client();

  Future<List<HistoriaClinica>> getAllHistorias() async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/historias-clinicas'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => HistoriaClinica.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar historias: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<HistoriaClinica> createHistoria(HistoriaClinica historia) async {
    try {
      final jsonData = historia.toCreateJson();
      print('Sending JSON: ${json.encode(jsonData)}');
      
      final response = await client.post(
        Uri.parse('$baseUrl/historias-clinicas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(jsonData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return HistoriaClinica.fromJson(json.decode(response.body));
      } else {
        print('Error response: ${response.body}');
        throw Exception('Error al crear historia: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> deleteHistoria(int id) async {
    try {
      final response = await client.delete(
        Uri.parse('$baseUrl/historias-clinicas/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Error al eliminar historia: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Buscar paciente por DNI
  Future<Paciente?> getPacienteByDni(String dni) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/pacientes/$dni'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Paciente.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null; // Paciente no encontrado
      } else {
        throw Exception('Error al buscar paciente: ${response.statusCode}');
      }
    } catch (e) {
      print('Error buscando paciente: $e');
      return null;
    }
  }

  // Buscar médico por CMP
  Future<Medico?> getMedicoByCmp(String cmp) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/medicos/$cmp'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Medico.fromJson(json.decode(response.body));
      } else if (response.statusCode == 404) {
        return null; // Médico no encontrado
      } else {
        throw Exception('Error al buscar médico: ${response.statusCode}');
      }
    } catch (e) {
      print('Error buscando médico: $e');
      return null;
    }
  }

  // Actualizar historia clínica
  Future<HistoriaClinica> updateHistoria(int id, HistoriaClinica historia) async {
    try {
      final jsonData = historia.toCreateJson();
      print('Updating JSON: ${json.encode(jsonData)}');
      
      final response = await client.put(
        Uri.parse('$baseUrl/historias-clinicas/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(jsonData),
      );

      if (response.statusCode == 200) {
        return HistoriaClinica.fromJson(json.decode(response.body));
      } else {
        print('Error response: ${response.body}');
        throw Exception('Error al actualizar historia: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}

// Provider
class HistoriaProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<HistoriaClinica> _historias = [];
  bool _isLoading = false;
  String? _error;

  List<HistoriaClinica> get historias => _historias;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadHistorias() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _historias = await _apiService.getAllHistorias();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createHistoria(HistoriaClinica historia) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newHistoria = await _apiService.createHistoria(historia);
      _historias.add(newHistoria);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteHistoria(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.deleteHistoria(id);
      _historias.removeWhere((h) => h.histId == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> updateHistoria(int id, HistoriaClinica historia) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedHistoria = await _apiService.updateHistoria(id, historia);
      final index = _historias.indexWhere((h) => h.histId == id);
      if (index != -1) {
        _historias[index] = updatedHistoria;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HistoriaProvider(),
      child: MaterialApp(
        title: 'Historias Clínicas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const HistoriasListPage(),
      ),
    );
  }
}

class HistoriasListPage extends StatefulWidget {
  const HistoriasListPage({super.key});

  @override
  State<HistoriasListPage> createState() => _HistoriasListPageState();
}

class _HistoriasListPageState extends State<HistoriasListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoriaProvider>().loadHistorias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historias Clínicas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () {
              context.read<HistoriaProvider>().loadHistorias();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<HistoriaProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.historias.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.clearError();
                      provider.loadHistorias();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (provider.historias.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.medical_information_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No hay historias clínicas registradas',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadHistorias(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: provider.historias.length,
              itemBuilder: (context, index) {
                final historia = provider.historias[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      'Historia #${historia.histId}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                historia.paciente.nombreCompleto,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.local_hospital,
                              size: 16,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                historia.medico.nombreCompleto,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          historia.histDiagnostico,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Editar', style: TextStyle(color: Colors.blue)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Eliminar', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          _navigateToEditHistoria(historia);
                        } else if (value == 'delete') {
                          _showDeleteDialog(historia.histId!);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateHistoriaPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Historia'),
      ),
    );
  }

  void _navigateToEditHistoria(HistoriaClinica historia) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditHistoriaPage(historia: historia),
      ),
    );
    
    if (result == true) {
      // Recargar la lista si se editó exitosamente
      if (mounted) {
        context.read<HistoriaProvider>().loadHistorias();
      }
    }
  }

  void _showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmar eliminación'),
          content: const Text('¿Está seguro de que desea eliminar esta historia clínica?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<HistoriaProvider>().deleteHistoria(id);

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Historia eliminada exitosamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (mounted) {
                  final error = context.read<HistoriaProvider>().error;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $error'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

class CreateHistoriaPage extends StatefulWidget {
  const CreateHistoriaPage({super.key});

  @override
  State<CreateHistoriaPage> createState() => _CreateHistoriaPageState();
}

class _CreateHistoriaPageState extends State<CreateHistoriaPage> {
  final _formKey = GlobalKey<FormState>();
  final _fechaController = TextEditingController();
  
  // Controladores del paciente
  final _pacDniController = TextEditingController();
  final _pacNombreController = TextEditingController();
  final _pacApellidoPaternoController = TextEditingController();
  final _pacApellidoMaternoController = TextEditingController();
  final _pacDireccionController = TextEditingController();
  final _pacTelefonoController = TextEditingController();
  
  // Controladores del médico
  final _medCmpController = TextEditingController();
  final _medNombreController = TextEditingController();
  final _medApellidosController = TextEditingController();
  final _espeNombreController = TextEditingController();
  
  // Controladores de la historia
  final _histDiagnosticoController = TextEditingController();
  final _histAnalisisController = TextEditingController();
  final _histTratamientoController = TextEditingController();
  
  DateTime? _selectedDate;
  final ApiService _apiService = ApiService();
  
  // Variables para autocompletado
  Paciente? _pacienteEncontrado;
  Medico? _medicoEncontrado;
  bool _buscandoPaciente = false;
  bool _buscandoMedico = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _fechaController.text = '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';
    
    // Listeners para autocompletado
    _pacDniController.addListener(_onDniChanged);
    _medCmpController.addListener(_onCmpChanged);
  }

  // Autocompletado de paciente por DNI
  void _onDniChanged() async {
    final dni = _pacDniController.text.trim();
    if (dni.length == 8) { // Solo buscar cuando tenga 8 dígitos
      setState(() {
        _buscandoPaciente = true;
        _pacienteEncontrado = null;
      });
      
      final paciente = await _apiService.getPacienteByDni(dni);
      
      setState(() {
        _buscandoPaciente = false;
        _pacienteEncontrado = paciente;
      });
      
      if (paciente != null) {
        // Rellenar automáticamente los campos
        _pacNombreController.text = paciente.pacNombre;
        _pacApellidoPaternoController.text = paciente.pacApellidoPaterno;
        _pacApellidoMaternoController.text = paciente.pacApellidoMaterno;
        _pacDireccionController.text = paciente.pacDireccion;
        _pacTelefonoController.text = paciente.pacTelefono;
      } else {
        // Limpiar campos si no se encuentra
        _pacNombreController.clear();
        _pacApellidoPaternoController.clear();
        _pacApellidoMaternoController.clear();
        _pacDireccionController.clear();
        _pacTelefonoController.clear();
      }
    }
  }

  // Autocompletado de médico por CMP
  void _onCmpChanged() async {
    final cmp = _medCmpController.text.trim();
    if (cmp.isNotEmpty && cmp.length >= 3) { // Buscar cuando tenga al menos 3 caracteres
      setState(() {
        _buscandoMedico = true;
        _medicoEncontrado = null;
      });
      
      final medico = await _apiService.getMedicoByCmp(cmp);
      
      setState(() {
        _buscandoMedico = false;
        _medicoEncontrado = medico;
      });
      
      if (medico != null) {
        // Rellenar automáticamente los campos
        _medNombreController.text = medico.medNombre;
        _medApellidosController.text = medico.medApellidos;
        _espeNombreController.text = medico.espeNombre;
      } else {
        // Limpiar campos si no se encuentra
        _medNombreController.clear();
        _medApellidosController.clear();
        _espeNombreController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Historia Clínica'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sección Paciente
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Datos del Paciente',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pacDniController,
                        decoration: InputDecoration(
                          labelText: 'DNI *',
                          border: const OutlineInputBorder(),
                          suffixIcon: _buscandoPaciente
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : _pacienteEncontrado != null
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : _pacDniController.text.length == 8
                                      ? const Icon(Icons.error, color: Colors.red)
                                      : null,
                          helperText: _pacienteEncontrado != null
                              ? 'Paciente encontrado: ${_pacienteEncontrado!.pacNombre}'
                              : _pacDniController.text.length == 8 && _pacienteEncontrado == null && !_buscandoPaciente
                                  ? 'Paciente no encontrado'
                                  : 'Ingresa DNI de 8 dígitos',
                          helperStyle: TextStyle(
                            color: _pacienteEncontrado != null
                                ? Colors.green
                                : _pacDniController.text.length == 8 && _pacienteEncontrado == null && !_buscandoPaciente
                                    ? Colors.red
                                    : Colors.grey,
                          ),
                        ),
                        maxLength: 8,
                        keyboardType: TextInputType.number,
                        validator: (value) => value?.isEmpty ?? true ? 'El DNI es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pacNombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          border: OutlineInputBorder(),
                        ),
                        readOnly: _pacienteEncontrado != null,
                        style: TextStyle(
                          color: _pacienteEncontrado != null ? Colors.grey[600] : null,
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'El nombre es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _pacApellidoPaternoController,
                              decoration: const InputDecoration(
                                labelText: 'Apellido Paterno *',
                                border: OutlineInputBorder(),
                              ),
                              readOnly: _pacienteEncontrado != null,
                              style: TextStyle(
                                color: _pacienteEncontrado != null ? Colors.grey[600] : null,
                              ),
                              validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _pacApellidoMaternoController,
                              decoration: const InputDecoration(
                                labelText: 'Apellido Materno *',
                                border: OutlineInputBorder(),
                              ),
                              readOnly: _pacienteEncontrado != null,
                              style: TextStyle(
                                color: _pacienteEncontrado != null ? Colors.grey[600] : null,
                              ),
                              validator: (value) => value?.isEmpty ?? true ? 'Requerido' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pacDireccionController,
                        decoration: const InputDecoration(
                          labelText: 'Dirección *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'La dirección es requerida' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _pacTelefonoController,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'El teléfono es requerido' : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Sección Médico
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Datos del Médico',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _medCmpController,
                        decoration: InputDecoration(
                          labelText: 'CMP *',
                          border: const OutlineInputBorder(),
                          suffixIcon: _buscandoMedico
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : _medicoEncontrado != null
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : _medCmpController.text.isNotEmpty && _medicoEncontrado == null && !_buscandoMedico
                                      ? const Icon(Icons.error, color: Colors.red)
                                      : null,
                          helperText: _medicoEncontrado != null
                              ? 'Médico encontrado: ${_medicoEncontrado!.medNombre}'
                              : _medCmpController.text.isNotEmpty && _medicoEncontrado == null && !_buscandoMedico
                                  ? 'Médico no encontrado'
                                  : 'Ingresa el CMP del médico',
                          helperStyle: TextStyle(
                            color: _medicoEncontrado != null
                                ? Colors.green
                                : _medCmpController.text.isNotEmpty && _medicoEncontrado == null && !_buscandoMedico
                                    ? Colors.red
                                    : Colors.grey,
                          ),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'El CMP es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _medNombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          border: OutlineInputBorder(),
                        ),
                        readOnly: _medicoEncontrado != null,
                        style: TextStyle(
                          color: _medicoEncontrado != null ? Colors.grey[600] : null,
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'El nombre es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _medApellidosController,
                        decoration: const InputDecoration(
                          labelText: 'Apellidos *',
                          border: OutlineInputBorder(),
                        ),
                        readOnly: _medicoEncontrado != null,
                        style: TextStyle(
                          color: _medicoEncontrado != null ? Colors.grey[600] : null,
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'Los apellidos son requeridos' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _espeNombreController,
                        decoration: const InputDecoration(
                          labelText: 'Especialidad *',
                          border: OutlineInputBorder(),
                        ),
                        readOnly: _medicoEncontrado != null,
                        style: TextStyle(
                          color: _medicoEncontrado != null ? Colors.grey[600] : null,
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'La especialidad es requerida' : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Sección Historia Clínica
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Historia Clínica',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _fechaController,
                        decoration: const InputDecoration(
                          labelText: 'Fecha de Atención *',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: _selectDate,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _histDiagnosticoController,
                        decoration: const InputDecoration(
                          labelText: 'Diagnóstico *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value?.isEmpty ?? true ? 'El diagnóstico es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _histAnalisisController,
                        decoration: const InputDecoration(
                          labelText: 'Análisis *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value?.isEmpty ?? true ? 'El análisis es requerido' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _histTratamientoController,
                        decoration: const InputDecoration(
                          labelText: 'Tratamiento *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value?.isEmpty ?? true ? 'El tratamiento es requerido' : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Botones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Consumer<HistoriaProvider>(
                      builder: (context, provider, child) {
                        return ElevatedButton(
                          onPressed: provider.isLoading ? null : _saveHistoria,
                          child: provider.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Guardar'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _fechaController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  Future<void> _saveHistoria() async {
    if (_formKey.currentState!.validate()) {
      final paciente = Paciente(
        pacDni: _pacDniController.text,
        pacNombre: _pacNombreController.text,
        pacApellidoPaterno: _pacApellidoPaternoController.text,
        pacApellidoMaterno: _pacApellidoMaternoController.text,
        pacDireccion: _pacDireccionController.text,
        pacTelefono: _pacTelefonoController.text,
      );

      final medico = Medico(
        medCmp: _medCmpController.text,
        medNombre: _medNombreController.text,
        medApellidos: _medApellidosController.text,
        espeNombre: _espeNombreController.text,
      );

      final historia = HistoriaClinica(
        paciente: paciente,
        medico: medico,
        histFechaAtencion: _selectedDate!,
        histDiagnostico: _histDiagnosticoController.text,
        histAnalisis: _histAnalisisController.text,
        histTratamiento: _histTratamientoController.text,
      );

      final success = await context.read<HistoriaProvider>().createHistoria(historia);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Historia clínica creada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        final error = context.read<HistoriaProvider>().error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pacDniController.removeListener(_onDniChanged);
    _medCmpController.removeListener(_onCmpChanged);
    _fechaController.dispose();
    _pacDniController.dispose();
    _pacNombreController.dispose();
    _pacApellidoPaternoController.dispose();
    _pacApellidoMaternoController.dispose();
    _pacDireccionController.dispose();
    _pacTelefonoController.dispose();
    _medCmpController.dispose();
    _medNombreController.dispose();
    _medApellidosController.dispose();
    _espeNombreController.dispose();
    _histDiagnosticoController.dispose();
    _histAnalisisController.dispose();
    _histTratamientoController.dispose();
    super.dispose();
  }
}

// Página para editar historia clínica
class EditHistoriaPage extends StatefulWidget {
  final HistoriaClinica historia;
  
  const EditHistoriaPage({
    super.key,
    required this.historia,
  });

  @override
  State<EditHistoriaPage> createState() => _EditHistoriaPageState();
}

class _EditHistoriaPageState extends State<EditHistoriaPage> {
  final _formKey = GlobalKey<FormState>();
  final _fechaController = TextEditingController();
  
  // Controladores de la historia (los únicos editables)
  final _histDiagnosticoController = TextEditingController();
  final _histAnalisisController = TextEditingController();
  final _histTratamientoController = TextEditingController();
  
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    
    // Inicializar con los datos existentes
    _selectedDate = widget.historia.histFechaAtencion;
    _fechaController.text = '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';
    
    // Solo los campos de historia clínica son editables
    _histDiagnosticoController.text = widget.historia.histDiagnostico;
    _histAnalisisController.text = widget.historia.histAnalisis;
    _histTratamientoController.text = widget.historia.histTratamiento;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Editar Historia Clínica'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información del paciente (solo lectura)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Paciente (No editable)',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('DNI: ${widget.historia.paciente.pacDni}', style: const TextStyle(fontSize: 16)),
                      Text('Nombre: ${widget.historia.paciente.pacNombre}', style: const TextStyle(fontSize: 16)),
                      Text('Apellidos: ${widget.historia.paciente.pacApellidoPaterno} ${widget.historia.paciente.pacApellidoMaterno}', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Información del médico (solo lectura)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_hospital, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(
                            'Médico (No editable)',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('CMP: ${widget.historia.medico.medCmp}', style: const TextStyle(fontSize: 16)),
                      Text('Nombre: ${widget.historia.medico.medNombre}', style: const TextStyle(fontSize: 16)),
                      Text('Apellidos: ${widget.historia.medico.medApellidos}', style: const TextStyle(fontSize: 16)),
                      Text('Especialidad: ${widget.historia.medico.espeNombre}', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Datos editables de la historia clínica
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.edit_note, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            'Historia Clínica (Editable)',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Fecha de atención
                      TextFormField(
                        controller: _fechaController,
                        decoration: const InputDecoration(
                          labelText: 'Fecha de Atención *',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null && picked != _selectedDate) {
                            setState(() {
                              _selectedDate = picked;
                              _fechaController.text = '${picked.day}/${picked.month}/${picked.year}';
                            });
                          }
                        },
                        validator: (value) => value?.isEmpty ?? true ? 'La fecha es requerida' : null,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Diagnóstico
                      TextFormField(
                        controller: _histDiagnosticoController,
                        decoration: const InputDecoration(
                          labelText: 'Diagnóstico *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value?.isEmpty ?? true ? 'El diagnóstico es requerido' : null,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Análisis
                      TextFormField(
                        controller: _histAnalisisController,
                        decoration: const InputDecoration(
                          labelText: 'Análisis *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value?.isEmpty ?? true ? 'El análisis es requerido' : null,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Tratamiento
                      TextFormField(
                        controller: _histTratamientoController,
                        decoration: const InputDecoration(
                          labelText: 'Tratamiento *',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 4,
                        validator: (value) => value?.isEmpty ?? true ? 'El tratamiento es requerido' : null,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Botones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _updateHistoria,
                      child: const Text('Actualizar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateHistoria() async {
    if (_formKey.currentState!.validate()) {
      // Crear historia actualizada manteniendo paciente y médico originales
      final updatedHistoria = HistoriaClinica(
        histId: widget.historia.histId,
        paciente: widget.historia.paciente, // Mantener paciente original
        medico: widget.historia.medico, // Mantener médico original
        histFechaAtencion: _selectedDate!,
        histDiagnostico: _histDiagnosticoController.text,
        histAnalisis: _histAnalisisController.text,
        histTratamiento: _histTratamientoController.text,
      );

      final success = await context.read<HistoriaProvider>().updateHistoria(
        widget.historia.histId!,
        updatedHistoria,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Historia clínica actualizada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Indicar éxito con true
        } else {
          final error = context.read<HistoriaProvider>().error;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _fechaController.dispose();
    _histDiagnosticoController.dispose();
    _histAnalisisController.dispose();
    _histTratamientoController.dispose();
    super.dispose();
  }
}
