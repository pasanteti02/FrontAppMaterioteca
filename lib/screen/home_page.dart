import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

// Modelo Materioteca
class Materioteca {
  String ambito;
  String norma;
  String categoria;
  String uso;
  String componente;
  String categoriaMp;
  String proveedor;
  String codigo;
  String nombre;
  String umb;
  String composicion;
  String ensayo;
  String normaRefencial;
  String anio;
  String unidad;
  String requisito;
  String observaciones;
  String aplicaCertificado;
  String manual;
  String herramientas;
  String normaDisponible;
  String planControl;
  String fecha;
  String requisitoFicha;
  String estatus;

  Materioteca({
    required this.ambito,
    required this.norma,
    required this.categoria,
    required this.uso,
    required this.componente,
    required this.categoriaMp,
    required this.proveedor,
    required this.codigo,
    required this.nombre,
    required this.umb,
    required this.composicion,
    required this.ensayo,
    required this.normaRefencial,
    required this.anio,
    required this.unidad,
    required this.requisito,
    required this.observaciones,
    required this.aplicaCertificado,
    required this.manual,
    required this.herramientas,
    required this.normaDisponible,
    required this.planControl,
    required this.fecha,
    required this.requisitoFicha,
    required this.estatus,
  });

  factory Materioteca.fromJson(Map<String, dynamic> json) => Materioteca(
        ambito: json['ambito'] ?? '',
        norma: json['norma'] ?? '',
        categoria: json['categoria'] ?? '',
        uso: json['uso'] ?? '',
        componente: json['componente'] ?? '',
        categoriaMp: json['categoriaMp'] ?? '',
        proveedor: json['proveedor'] ?? '',
        codigo: json['codigo'] ?? '',
        nombre: json['nombre'] ?? '',
        umb: json['umb'] ?? '',
        composicion: json['composicion'] ?? '',
        ensayo: json['ensayo'] ?? '',
        normaRefencial: json['normaRefencial'] ?? '',
        anio: json['anio'] ?? '',
        unidad: json['unidad'] ?? '',
        requisito: json['requisito'] ?? '',
        observaciones: json['observaciones'] ?? '',
        aplicaCertificado: json['aplicaCertificado'] ?? '',
        manual: json['manual'] ?? '',
        herramientas: json['herramientas'] ?? '',
        normaDisponible: json['normaDisponible'] ?? '',
        planControl: json['planControl'] ?? '',
        fecha: json['fecha'] ?? '',
        requisitoFicha: json['requisitoFicha'] ?? '',
        estatus: json['estatus'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'ambito': ambito,
        'norma': norma,
        'categoria': categoria,
        'uso': uso,
        'componente': componente,
        'categoriaMp': categoriaMp,
        'proveedor': proveedor,
        'codigo': codigo,
        'nombre': nombre,
        'umb': umb,
        'composicion': composicion,
        'ensayo': ensayo,
        'normaRefencial': normaRefencial,
        'anio': anio,
        'unidad': unidad,
        'requisito': requisito,
        'observaciones': observaciones,
        'aplicaCertificado': aplicaCertificado,
        'manual': manual,
        'herramientas': herramientas,
        'normaDisponible': normaDisponible,
        'planControl': planControl,
        'fecha': fecha,
        'requisitoFicha': requisitoFicha,
        'estatus': estatus,
      };
}

// HomePage con CRUD completo y logs detallados
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String apiUrl = 'http://localhost:50982/api/materioteca';
  List<Materioteca> lista = [];
  List<Materioteca> listaFiltrada = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  Future<void> checkConnectionAndFetch() async {
    print('🔹 Verificando conexión a internet...');
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      print('Conectividad detectada: $connectivityResult');
      if (connectivityResult == ConnectivityResult.none) {
        print('❌ No hay conexión a internet. Reintentando...');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No hay conexión a internet. Reintentando...')),
        );
        await Future.delayed(Duration(seconds: 3));
        await checkConnectionAndFetch(); // Reintenta
      } else {
        print('✅ Conexión detectada, intentando obtener Materioteca...');
        await fetchMaterioteca();
      }
    } catch (e, st) {
      print('❌ Error en checkConnectionAndFetch: $e');
      print(st);
    }
  }

  Future<void> fetchMaterioteca() async {
    print('🔹 fetchMaterioteca: Intentando conectar a $apiUrl');
    try {
      final response = await http.get(Uri.parse(apiUrl));
      print('🔹 Status code: ${response.statusCode}');
      print('🔹 Response body: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          lista = data.map((e) => Materioteca.fromJson(e)).toList();
          listaFiltrada = List.from(lista);
        });
        print('✅ Materioteca cargada correctamente, total: ${lista.length}');
      } else {
        print('❌ Error al cargar Materioteca: Código ${response.statusCode}');
        showError('Error al cargar Materioteca: Código ${response.statusCode}');
      }
    } catch (e, st) {
      print('❌ Error de conexión en fetchMaterioteca: $e');
      print(st);
      showError('Error de conexión: $e');
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> deleteMaterioteca(String codigo) async {
    final url = '$apiUrl/$codigo';
    print('🔹 Intentando eliminar Materioteca con código: $codigo, URL: $url');
    try {
      final response = await http.delete(Uri.parse(url));
      print('🔹 Delete status code: ${response.statusCode}');
      print('🔹 Delete response body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Elemento eliminado correctamente');
        await fetchMaterioteca();
      } else {
        print('❌ Error al eliminar elemento: Código ${response.statusCode}');
        showError('Error al eliminar el elemento: Código ${response.statusCode}');
      }
    } catch (e, st) {
      print('❌ Error de conexión al eliminar: $e');
      print(st);
      showError('Error de conexión al eliminar: $e');
    }
  }

  Future<void> addOrUpdateMaterioteca({Materioteca? item}) async {
    final result = await showDialog<Materioteca>(
      context: context,
      builder: (_) => MateriotecaForm(item: item),
    );

    if (result != null) {
      final url = item == null ? apiUrl : '$apiUrl/${item.codigo}';
      final method = item == null ? 'POST' : 'PUT';
      print('🔹 Intentando $method a URL: $url');
      print('🔹 Body: ${json.encode(result.toJson())}');
      try {
        final response = item == null
            ? await http.post(Uri.parse(apiUrl),
                headers: {'Content-Type': 'application/json'},
                body: json.encode(result.toJson()))
            : await http.put(Uri.parse(url),
                headers: {'Content-Type': 'application/json'},
                body: json.encode(result.toJson()));

        print('🔹 Status code: ${response.statusCode}');
        print('🔹 Response body: ${response.body}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          print('✅ Elemento guardado correctamente');
          await fetchMaterioteca();
        } else {
          print('❌ Error al guardar elemento: Código ${response.statusCode}');
          showError('Error al guardar el elemento: Código ${response.statusCode}');
        }
      } catch (e, st) {
        print('❌ Error de conexión al guardar: $e');
        print(st);
        showError('Error de conexión al guardar: $e');
      }
    } else {
      print('ℹ️ Cancelado por usuario');
    }
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        listaFiltrada = List.from(lista);
      });
    } else {
      setState(() {
        listaFiltrada = lista
            .where((item) =>
                item.codigo.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  void showDetail(Materioteca item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Código: ${item.codigo}'),
              Text('Ámbito: ${item.ambito}'),
              Text('Norma: ${item.norma}'),
              Text('Categoría: ${item.categoria}'),
              Text('Uso: ${item.uso}'),
              Text('Proveedor: ${item.proveedor}'),
              Text('Componente: ${item.componente}'),
              Text('Composición: ${item.composicion}'),
              Text('Ensayo: ${item.ensayo}'),
              Text('Norma Referencial: ${item.normaRefencial}'),
              Text('Año: ${item.anio}'),
              Text('Unidad: ${item.unidad}'),
              Text('Requisito: ${item.requisito}'),
              Text('Observaciones: ${item.observaciones}'),
              Text('Aplica Certificado: ${item.aplicaCertificado}'),
              Text('Manual: ${item.manual}'),
              Text('Herramientas: ${item.herramientas}'),
              Text('Norma Disponible: ${item.normaDisponible}'),
              Text('Plan de Control: ${item.planControl}'),
              Text('Fecha: ${item.fecha}'),
              Text('Requisito Ficha: ${item.requisitoFicha}'),
              Text('Estatus: ${item.estatus}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              addOrUpdateMaterioteca(item: item);
            },
            child: Text('Editar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteMaterioteca(item.codigo);
            },
            child: Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/fondo.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar por código...',
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: filterSearch,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.qr_code_scanner),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: listaFiltrada.isEmpty
                    ? Center(
                        child: Text(
                          'No hay elementos',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: listaFiltrada.length,
                        itemBuilder: (context, index) {
                          final item = listaFiltrada[index];
                          return Card(
                            color: Colors.white.withOpacity(0.9),
                            margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: ListTile(
                              title: Text(item.nombre),
                              subtitle: Text('Código: ${item.codigo}'),
                              onTap: () => showDetail(item),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => addOrUpdateMaterioteca(),
      ),
    );
  }
}

// Formulario para agregar o actualizar
class MateriotecaForm extends StatefulWidget {
  final Materioteca? item;
  MateriotecaForm({this.item});

  @override
  _MateriotecaFormState createState() => _MateriotecaFormState();
}

class _MateriotecaFormState extends State<MateriotecaForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nombreController;
  late TextEditingController codigoController;

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController(text: widget.item?.nombre ?? '');
    codigoController = TextEditingController(text: widget.item?.codigo ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Agregar Materioteca' : 'Editar Materioteca'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: codigoController,
                decoration: InputDecoration(labelText: 'Código'),
                validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
              ),
              TextFormField(
                controller: nombreController,
                decoration: InputDecoration(labelText: 'Nombre'),
                validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newItem = Materioteca(
                ambito: '',
                norma: '',
                categoria: '',
                uso: '',
                componente: '',
                categoriaMp: '',
                proveedor: '',
                codigo: codigoController.text,
                nombre: nombreController.text,
                umb: '',
                composicion: '',
                ensayo: '',
                normaRefencial: '',
                anio: '',
                unidad: '',
                requisito: '',
                observaciones: '',
                aplicaCertificado: '',
                manual: '',
                herramientas: '',
                normaDisponible: '',
                planControl: '',
                fecha: '',
                requisitoFicha: '',
                estatus: '',
              );
              Navigator.pop(context, newItem);
            }
          },
          child: Text('Guardar'),
        ),
      ],
    );
  }
}
