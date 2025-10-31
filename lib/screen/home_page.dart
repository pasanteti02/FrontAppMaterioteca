import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'qr_scan_page.dart';
import '../users_page.dart'; // <<< NUEVO: pantalla de Administradores
import 'package:materioteca/global.dart';

/// =========================
/// Modelo Materioteca
/// =========================

const List<String> kEstatusOptions = <String>[
  'Liberado',
  'En proceso',
  'Obsoleto',
];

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

/// =========================
/// Catálogos genéricos
/// =========================
class RefItem {
  final int id;
  final String descripcion;
  RefItem({required this.id, required this.descripcion});

  factory RefItem.fromJson(Map<String, dynamic> j) {
    final rawId = j['id'] ?? j['Id'];
    final rawDes = j['descripcion'] ?? j['Descripcion'];

    final id = rawId is int
        ? rawId
        : rawId is num
        ? rawId.toInt()
        : int.tryParse(rawId?.toString() ?? '');

    if (id == null) {
      throw FormatException('Id inválido en RefItem: $rawId');
    }

    return RefItem(id: id, descripcion: (rawDes ?? '').toString());
  }

  Map<String, dynamic> toJson() => {'id': id, 'descripcion': descripcion};
}

class RefApi {
  final String
  baseApi; 
  final String resource; 
  RefApi({required this.baseApi, required this.resource});

  Uri _u([String extra = '']) =>
      Uri.parse('$baseApi/$resource${extra.isNotEmpty ? '/$extra' : ''}');

  Future<List<RefItem>> list() async {
    final r = await http.get(_u());
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('GET $resource => ${r.statusCode} ${r.body}');
    }
    final List data = (r.body.isEmpty) ? [] : (jsonDecode(r.body) as List);
    return data.map((e) => RefItem.fromJson(e)).toList();
  }

  Future<void> create(String descripcion) async {
    final r = await http.post(
      _u(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'descripcion': descripcion}),
    );
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('POST $resource => ${r.statusCode} ${r.body}');
    }
  }

  Future<void> update(int id, String descripcion) async {
    final r = await http.put(
      _u(id.toString()),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'descripcion': descripcion}),
    );
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('PUT $resource/$id => ${r.statusCode} ${r.body}');
    }
  }

  Future<void> delete(int id) async {
    final r = await http.delete(_u(id.toString()));
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('DELETE $resource/$id => ${r.statusCode} ${r.body}');
    }
  }
}

class GenericCrudPage extends StatefulWidget {
  final String titulo;
  final RefApi api;
  const GenericCrudPage({super.key, required this.titulo, required this.api});

  @override
  State<GenericCrudPage> createState() => _GenericCrudPageState();
}

class _GenericCrudPageState extends State<GenericCrudPage> {
  List<RefItem> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.api.list();
      if (!mounted) return;
      setState(() {
        items = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando ${widget.titulo}: $e')),
      );
    }
  }

  Future<void> _showEditor({RefItem? item}) async {
    final ctrl = TextEditingController(text: item?.descripcion ?? '');
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          item == null ? 'Nuevo ${widget.titulo}' : 'Editar ${widget.titulo}',
        ),
        content: Form(
          key: key,
          child: TextFormField(
            controller: ctrl,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Requerido' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        if (item == null) {
          await widget.api.create(ctrl.text.trim());
        } else {
          await widget.api.update(item.id, ctrl.text.trim());
        }
        await _load();
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error guardando: $e')));
      }
    }
  }

  Future<void> _confirmDelete(RefItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar'),
        content: Text('¿Eliminar "${item.descripcion}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.api.delete(item.id);
        await _load();
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error eliminando: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? const Center(child: Text('Sin registros'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final it = items[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(it.descripcion),
                    subtitle: Text('ID: ${it.id}'),
                    onTap: () => _showEditor(item: it),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(it),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }
}

/// =========================
/// Página de detalle con QR + Imprimir
/// =========================
class MateriotecaDetailPage extends StatelessWidget {
  final Materioteca item;
  final void Function(Materioteca)? onEdit;
  final void Function(String)? onDelete;

  const MateriotecaDetailPage({
    super.key,
    required this.item,
    this.onEdit,
    this.onDelete,
  });

Future<void> _printItem() async {
  // Tamaño de la etiqueta: 70 mm (ancho) x 35 mm (alto)
  final labelFormat = PdfPageFormat(
    70 * PdfPageFormat.mm,
    35 * PdfPageFormat.mm,
  );

  final pdf = pw.Document();

  // Colores
  final navy = PdfColor.fromInt(0xFF0A2A66);
  final white = PdfColors.white;
  final red = PdfColors.red;

  // Tipografías (más compactas para 35 mm de alto)
  final titleStyle = pw.TextStyle(
    fontSize: 11, // título/material
    fontWeight: pw.FontWeight.bold,
    color: white,
  );
  final codigoLabelStyle = pw.TextStyle(
    fontSize: 9,
    fontWeight: pw.FontWeight.bold,
    color: white,
  );
  final codigoValueStyle = pw.TextStyle(
    fontSize: 10,
    fontWeight: pw.FontWeight.bold,
    color: red,
  );

  // Normaliza nombre
  final nombre = (item.nombre).toUpperCase();

  pdf.addPage(
    pw.Page(
      pageFormat: labelFormat,
      margin: pw.EdgeInsets.zero,
      build: (_) {
        return pw.Container(
          color: navy,
          padding: const pw.EdgeInsets.all(6), // padding compacto
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // QR
              pw.Container(
                width: 22 * PdfPageFormat.mm,
                height: 22 * PdfPageFormat.mm,
                decoration: pw.BoxDecoration(
                  color: white,
                  borderRadius: pw.BorderRadius.circular(3),
                ),
                padding: const pw.EdgeInsets.all(3),
                child: pw.Center(
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: item.codigo,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              pw.SizedBox(width: 6),
              // Texto
              pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Nombre (máx 2 líneas)
                    pw.Text(
                      nombre,
                      style: titleStyle,
                      maxLines: 2,
                      softWrap: true,
                    ),
                    pw.SizedBox(height: 4),
                    // Código
                    pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: 'CÓDIGO SAP: ',
                            style: codigoLabelStyle,
                          ),
                          pw.TextSpan(
                            text: item.codigo,
                            style: codigoValueStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  // Importante: en el diálogo de impresión, desactiva "ajustar a página" para respetar 70x35 mm.
  await Printing.layoutPdf(onLayout: (format) async => pdf.save());
}

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionsEnabled = onEdit != null || onDelete != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.nombre),
        actions: actionsEnabled
            ? [
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit),
                    onPressed: () => onEdit!(item),
                  ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Eliminar',
                    icon: const Icon(Icons.delete),
                    onPressed: () => onDelete!(item.codigo),
                  ),
                IconButton(
                  tooltip: 'Imprimir etiqueta',
                  icon: const Icon(Icons.local_printshop),
                  onPressed: _printItem,
                ),
              ]
            : [
                IconButton(
                  tooltip: 'Imprimir etiqueta',
                  icon: const Icon(Icons.local_printshop),
                  onPressed: _printItem,
                ),
              ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle(
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Código', item.codigo),
                  _row('Ámbito', item.ambito),
                  _row('Norma', item.norma),
                  _row('Categoría', item.categoria),
                  _row('Uso', item.uso),
                  _row('Proveedor', item.proveedor),
                  _row('Componente', item.componente),
                  _row('Composición', item.composicion),
                  _row('Ensayo', item.ensayo),
                  _row('Norma Referencial', item.normaRefencial),
                  _row('Año', item.anio),
                  _row('Unidad', item.unidad),
                  _row('Requisito', item.requisito),
                  _row('Observaciones', item.observaciones),
                  _row('Aplica Certificado', item.aplicaCertificado),
                  _row('Manual', item.manual),
                  _row('Herramientas', item.herramientas),
                  _row('Norma Disponible', item.normaDisponible),
                  _row('Plan de Control', item.planControl),
                  _row('Fecha', item.fecha),
                  _row('Requisito Ficha', item.requisitoFicha),
                  _row('Estatus', item.estatus),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: QrImageView(
                        data: item.codigo,
                        version: QrVersions.auto,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: FilledButton.icon(
                      onPressed: _printItem,
                      icon: const Icon(Icons.print),
                      label: const Text('Imprimir ficha'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// =========================
/// HomePage (ACTUALIZADO con permisos)
/// =========================
class HomePage extends StatefulWidget {
  final bool canEdit; // <<< NUEVO
  final String userCode; // <<< NUEVO

  const HomePage({Key? key, required this.canEdit, required this.userCode})
    : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Materioteca endpoint
  final String apiUrl = '$urlService/ServiceMaterioteca/api/materioteca';
  // Base API para catálogos
  static  String baseApi ='$urlService/ServiceMaterioteca/api/catalogos';

  // RefApi por cada catálogo
  final _apiAmbito = RefApi(baseApi: baseApi, resource: 'ambito');
  final _apiCategoria = RefApi(baseApi: baseApi, resource: 'categoria');
  final _apiUso = RefApi(baseApi: baseApi, resource: 'uso');
  final _apiComponente = RefApi(baseApi: baseApi, resource: 'componente');
  final _apiCategoriaMp = RefApi(baseApi: baseApi, resource: 'categoria-mp');
  final _apiProveedor = RefApi(baseApi: baseApi, resource: 'proveedor');
  final _apiUnidadMedida = RefApi(baseApi: baseApi, resource: 'unidad-medida');
  final _apiEnsayoPrueba = RefApi(baseApi: baseApi, resource: 'ensayo-prueba');
  final _apiNormaReferenciada = RefApi(
    baseApi: baseApi,
    resource: 'norma-referenciada',
  );

  Map<String, List<RefItem>> _catalogos = {};
  bool _loadingCatalogos = false;
  Object? _catalogError;

  List<Materioteca> lista = [];
  List<Materioteca> listaFiltrada = [];
  final TextEditingController searchController = TextEditingController();

  bool get _isAdmin => widget.canEdit;

  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  Future<void> _loadCatalogos() async {
    setState(() {
      _loadingCatalogos = true;
      _catalogError = null;
    });

    final errores = <String, String>{};

    Future<List<RefItem>> _tryLoad(String key, RefApi api) async {
      try {
        final res = await api.list();
        return res;
      } catch (e) {
        errores[key] = e.toString();
        return <RefItem>[];
      }
    }

    List<RefItem> _fromStrings(List<String> opts) => List<RefItem>.generate(
      opts.length,
      (i) => RefItem(id: i + 1, descripcion: opts[i]),
    );

    RefItem _placeholder() =>
        RefItem(id: 0, descripcion: '-- Seleccione una opción --');

    List<RefItem> _withPlaceholder(List<RefItem> list) {
      final hasPH = list.any(
        (e) =>
            e.id == 0 ||
            e.descripcion.trim().toLowerCase().contains('seleccione'),
      );
      final copy = List<RefItem>.from(list);
      if (!hasPH) {
        copy.insert(0, _placeholder());
      } else {
        final idx = copy.indexWhere(
          (e) =>
              e.id == 0 ||
              e.descripcion.trim().toLowerCase().contains('seleccione'),
        );
        if (idx > 0) {
          final ph = copy.removeAt(idx);
          copy.insert(0, ph);
        }
      }
      if (copy.isEmpty) copy.add(_placeholder());
      return copy;
    }

    try {
      final ambito = _withPlaceholder(await _tryLoad('ambito', _apiAmbito));
      final categoria = _withPlaceholder(
        await _tryLoad('categoria', _apiCategoria),
      );
      final uso = _withPlaceholder(await _tryLoad('uso', _apiUso));
      final componente = _withPlaceholder(
        await _tryLoad('componente', _apiComponente),
      );
      final categoriaMp = _withPlaceholder(
        await _tryLoad('categoriaMp', _apiCategoriaMp),
      );
      final proveedor = _withPlaceholder(
        await _tryLoad('proveedor', _apiProveedor),
      );
      final unidad = _withPlaceholder(
        await _tryLoad('unidad', _apiUnidadMedida),
      );
      final ensayo = _withPlaceholder(
        await _tryLoad('ensayo', _apiEnsayoPrueba),
      );
      final normaRefencial = _withPlaceholder(
        await _tryLoad('normaRefencial', _apiNormaReferenciada),
      );

      final estatus = _withPlaceholder(_fromStrings(kEstatusOptions));

      _catalogos = {
        'ambito': ambito,
        'categoria': categoria,
        'uso': uso,
        'componente': componente,
        'categoriaMp': categoriaMp,
        'proveedor': proveedor,
        'unidad': unidad,
        'ensayo': ensayo,
        'normaRefencial': normaRefencial,
        'estatus': estatus,
      };

      _catalogError = errores.isNotEmpty
          ? 'Catálogos con error: ${errores.keys.join(', ')}'
          : null;
    } finally {
      if (mounted) setState(() => _loadingCatalogos = false);
    }
  }

  Future<void> _buscarPorCodigo(String codigo) async {
    final url = '$apiUrl/$codigo';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final item = Materioteca.fromJson(data);
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MateriotecaDetailPage(
              item: item,
              onEdit: _isAdmin
                  ? (it) async {
                      Navigator.pop(context);
                      await addOrUpdateMaterioteca(item: it);
                    }
                  : null,
              onDelete: _isAdmin
                  ? (codigo) async {
                      Navigator.pop(context);
                      await deleteMaterioteca(codigo);
                    }
                  : null,
            ),
          ),
        );
      } else if (response.statusCode == 404) {
        showError('No se encontró ningún registro con el código: $codigo');
      } else {
        showError('Error al buscar: código ${response.statusCode}');
      }
    } catch (e) {
      showError('Error de conexión: $e');
    }
  }

  Future<void> checkConnectionAndFetch() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sin conexión. Reintentando...')),
        );
        await Future.delayed(const Duration(seconds: 3));
        await checkConnectionAndFetch();
      } else {
        await _loadCatalogos();
        await fetchMaterioteca();
      }
    } catch (e) {
      showError('Error de conectividad: $e');
    }
  }

  Future<void> fetchMaterioteca() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          lista = data.map((e) => Materioteca.fromJson(e)).toList();
          listaFiltrada = List.from(lista);
        });
      } else {
        showError('Error al cargar: Código ${response.statusCode}');
      }
    } catch (e) {
      showError('Error de conexión: $e');
    }
  }

  void showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> deleteMaterioteca(String codigo) async {
    if (!_isAdmin) return;
    final url = '$apiUrl/$codigo';
    try {
      final response = await http.delete(Uri.parse(url));
      if (response.statusCode == 200) {
        await fetchMaterioteca();
      } else {
        showError('Error al eliminar: Código ${response.statusCode}');
      }
    } catch (e) {
      showError('Error de conexión al eliminar: $e');
    }
  }

  Future<void> addOrUpdateMaterioteca({Materioteca? item}) async {
    if (!_isAdmin) {
      showError('Solo lectura. No tienes permisos para editar.');
      return;
    }

    if (_catalogos.isEmpty && !_loadingCatalogos) {
      await _loadCatalogos();
    }

    final result = await showDialog<Materioteca>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MateriotecaForm(
        item: item,
        catalogos: _catalogos,
        onRetryCatalogs: _loadCatalogos,
        catalogError: _catalogError,
      ),
    );

    if (result != null) {
      final url = item == null ? apiUrl : '$apiUrl/${item.codigo}';
      try {
        final response = item == null
            ? await http.post(
                Uri.parse(apiUrl),
                headers: {'Content-Type': 'application/json'},
                body: json.encode(result.toJson()),
              )
            : await http.put(
                Uri.parse(url),
                headers: {'Content-Type': 'application/json'},
                body: json.encode(result.toJson()),
              );

        if (response.statusCode == 200 || response.statusCode == 201) {
          await fetchMaterioteca();
        } else {
          showError('Error al guardar: Código ${response.statusCode}');
        }
      } catch (e) {
        showError('Error de conexión al guardar: $e');
      }
    }
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      setState(() => listaFiltrada = List.from(lista));
    } else {
      setState(() {
        final q = query.toLowerCase();
        listaFiltrada = lista
            .where(
              (item) =>
                  item.codigo.toLowerCase().contains(q) ||
                  item.nombre.toLowerCase().contains(q),
            )
            .toList();
      });
    }
  }

  Drawer _buildDrawer(BuildContext context) {
    void openCrud(String titulo, String resource) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GenericCrudPage(
            titulo: titulo,
            api: RefApi(baseApi: baseApi, resource: resource),
          ),
        ),
      );
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.userCode),
              accountEmail: Text(_isAdmin ? 'Administrador' : 'Solo lectura'),
              currentAccountPicture: CircleAvatar(
                child: Text(
                  widget.userCode.isNotEmpty ? widget.userCode[0] : '?',
                ),
              ),
            ),
            if (_isAdmin) ...[
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text('Administradores'),
                subtitle: const Text('Gestionar lista de admins'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          UsersPage(canEdit: true, userCode: widget.userCode),
                    ),
                  );
                },
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Text(
                  'Catálogos',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.public),
                title: const Text('Ámbito'),
                onTap: () => openCrud('Ámbito', 'ambito'),
              ),
              ListTile(
                leading: const Icon(Icons.category),
                title: const Text('Categorías'),
                onTap: () => openCrud('Categoría', 'categoria'),
              ),
              ListTile(
                leading: const Icon(Icons.workspaces),
                title: const Text('Uso'),
                onTap: () => openCrud('Uso', 'uso'),
              ),
              ListTile(
                leading: const Icon(Icons.extension),
                title: const Text('Componentes'),
                onTap: () => openCrud('Componente', 'componente'),
              ),
              ListTile(
                leading: const Icon(Icons.layers),
                title: const Text('Categoría MP'),
                onTap: () => openCrud('Categoría MP', 'categoria-mp'),
              ),
              ListTile(
                leading: const Icon(Icons.business),
                title: const Text('Proveedor'),
                onTap: () => openCrud('Proveedor', 'proveedor'),
              ),
              ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text('Unidad de medida'),
                onTap: () => openCrud('Unidad de medida', 'unidad-medida'),
              ),
              ListTile(
                leading: const Icon(Icons.science),
                title: const Text('Ensayo prueba'),
                onTap: () => openCrud('Ensayo prueba', 'ensayo-prueba'),
              ),
              ListTile(
                leading: const Icon(Icons.rule_folder),
                title: const Text('Norma referenciada actualizada'),
                onTap: () =>
                    openCrud('Norma referenciada', 'norma-referenciada'),
              ),
            ] else ...[
              const ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Modo solo lectura'),
                subtitle: Text(
                  'Solicita acceso a un administrador para editar',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fabDisabled = _loadingCatalogos || !_isAdmin;

    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: AppBar(
        title: const Text('Materioteca'),
        actions: [
          IconButton(
            tooltip: 'Recargar catálogos',
            onPressed: _loadingCatalogos ? null : _loadCatalogos,
            icon: const Icon(Icons.refresh),
          ),
          if (!_isAdmin)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.visibility, color: Colors.white70),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/fondo.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (_loadingCatalogos)
                const LinearProgressIndicator(minHeight: 3),
              if (_catalogError != null)
                Container(
                  width: double.infinity,
                  color: Colors.amber.shade100,
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Atención: $_catalogError',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar por código o nombre...',
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: filterSearch,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: () async {
                          final codigo = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QrScanPage(),
                            ),
                          );
                          if (codigo != null && codigo.toString().isNotEmpty) {
                            await _buscarPorCodigo(codigo.toString());
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: listaFiltrada.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay elementos',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: listaFiltrada.length,
                        itemBuilder: (context, index) {
                          final item = listaFiltrada[index];
                          return Card(
                            color: Colors.white.withOpacity(0.97),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              title: Text(
                                item.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text('Código: ${item.codigo}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MateriotecaDetailPage(
                                      item: item,
                                      onEdit: _isAdmin
                                          ? (it) async {
                                              Navigator.pop(context);
                                              await addOrUpdateMaterioteca(
                                                item: it,
                                              );
                                            }
                                          : null,
                                      onDelete: _isAdmin
                                          ? (codigo) async {
                                              Navigator.pop(context);
                                              await deleteMaterioteca(codigo);
                                            }
                                          : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: fabDisabled ? null : () => addOrUpdateMaterioteca(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }
}

/// =========================
/// Formulario Materioteca (sin cambios de permisos aquí; se controla arriba)
/// =========================
class MateriotecaForm extends StatefulWidget {
  final Materioteca? item;
  final Map<String, List<RefItem>> catalogos;
  final Future<void> Function()? onRetryCatalogs;
  final Object? catalogError;

  const MateriotecaForm({
    super.key,
    this.item,
    required this.catalogos,
    this.onRetryCatalogs,
    this.catalogError,
  });

  @override
  State<MateriotecaForm> createState() => _MateriotecaFormState();
}

class _MateriotecaFormState extends State<MateriotecaForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController codigoCtrl;
  late final TextEditingController nombreCtrl;
  late final TextEditingController normaCtrl;
  late final TextEditingController umbCtrl;
  late final TextEditingController composicionCtrl;
  late final TextEditingController anioCtrl;
  late final TextEditingController requisitoCtrl;
  late final TextEditingController observacionesCtrl;
  late final TextEditingController aplicaCertificadoCtrl;
  late final TextEditingController manualCtrl;
  late final TextEditingController herramientasCtrl;
  late final TextEditingController normaDisponibleCtrl;
  late final TextEditingController planControlCtrl;
  late final TextEditingController fechaCtrl;
  late final TextEditingController requisitoFichaCtrl;

  String? ambitoSel;
  String? categoriaSel;
  String? usoSel;
  String? componenteSel;
  String? categoriaMpSel;
  String? proveedorSel;
  String? unidadSel;
  String? ensayoSel;
  String? normaRefSel;
  String? estatusSel;

  bool _checkingCode = false;
  bool _codeValid = false;
  bool _touchedCode = false;

  bool get _isCreating => widget.item == null;
  bool get _fieldsEnabled => _isCreating ? _codeValid : true;

  static const String _nombreServiceUrl =
      'https://outgoapp.plasticaucho.com:443/WSHPCementado/api/Cementado/ConsultaNombreMaterial';

  @override
  void initState() {
    super.initState();
    final it = widget.item;

    codigoCtrl = TextEditingController(text: it?.codigo ?? '');
    nombreCtrl = TextEditingController(text: it?.nombre ?? '');
    normaCtrl = TextEditingController(text: it?.norma ?? '');
    umbCtrl = TextEditingController(text: it?.umb ?? '');
    composicionCtrl = TextEditingController(text: it?.composicion ?? '');
    anioCtrl = TextEditingController(text: it?.anio ?? '');
    requisitoCtrl = TextEditingController(text: it?.requisito ?? '');
    observacionesCtrl = TextEditingController(text: it?.observaciones ?? '');
    aplicaCertificadoCtrl = TextEditingController(
      text: it?.aplicaCertificado ?? '',
    );
    manualCtrl = TextEditingController(text: it?.manual ?? '');
    herramientasCtrl = TextEditingController(text: it?.herramientas ?? '');
    normaDisponibleCtrl = TextEditingController(
      text: it?.normaDisponible ?? '',
    );
    planControlCtrl = TextEditingController(text: it?.planControl ?? '');
    fechaCtrl = TextEditingController(text: it?.fecha ?? '');
    requisitoFichaCtrl = TextEditingController(text: it?.requisitoFicha ?? '');

    ambitoSel = (it?.ambito ?? '').isNotEmpty ? it!.ambito : null;
    categoriaSel = (it?.categoria ?? '').isNotEmpty ? it!.categoria : null;
    usoSel = (it?.uso ?? '').isNotEmpty ? it!.uso : null;
    componenteSel = (it?.componente ?? '').isNotEmpty ? it!.componente : null;
    categoriaMpSel = (it?.categoriaMp ?? '').isNotEmpty
        ? it!.categoriaMp
        : null;
    proveedorSel = (it?.proveedor ?? '').isNotEmpty ? it!.proveedor : null;
    unidadSel = (it?.unidad ?? '').isNotEmpty ? it!.unidad : null;
    ensayoSel = (it?.ensayo ?? '').isNotEmpty ? it!.ensayo : null;
    normaRefSel = (it?.normaRefencial ?? '').isNotEmpty
        ? it!.normaRefencial
        : null;
    estatusSel = (it?.estatus ?? '').isNotEmpty ? it!.estatus : null;

    if (!_isCreating) {
      _codeValid = true;
    }
  }

  @override
  void dispose() {
    codigoCtrl.dispose();
    nombreCtrl.dispose();
    normaCtrl.dispose();
    umbCtrl.dispose();
    composicionCtrl.dispose();
    anioCtrl.dispose();
    requisitoCtrl.dispose();
    observacionesCtrl.dispose();
    aplicaCertificadoCtrl.dispose();
    manualCtrl.dispose();
    herramientasCtrl.dispose();
    normaDisponibleCtrl.dispose();
    planControlCtrl.dispose();
    fechaCtrl.dispose();
    requisitoFichaCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, {String? hint, Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        suffixIcon: suffix,
      );

  String? _safeValue(String? value, List<DropdownMenuItem<String>> items) {
    if (value == null) return null;
    return items.any((i) => i.value == value) ? value : null;
  }

  List<DropdownMenuItem<String>> _itemsFromUnique(String key) {
    final raw = List<RefItem>.from(widget.catalogos[key] ?? const <RefItem>[]);
    final seen = <String>{};
    final dedup = <RefItem>[];

    for (final it in raw) {
      final k = it.descripcion.trim().toLowerCase();
      if (seen.add(k)) dedup.add(it);
    }

    final hasPH = dedup.any(
      (e) =>
          e.id == 0 ||
          e.descripcion.trim().toLowerCase().contains('seleccione'),
    );
    if (!hasPH) {
      dedup.insert(
        0,
        RefItem(id: 0, descripcion: '-- Seleccione una opción --'),
      );
    }

    return dedup
        .map(
          (e) => DropdownMenuItem<String>(
            value: e.descripcion,
            child: Text(e.descripcion, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList();
  }

  Widget _sectionTitle(String text, {IconData icon = Icons.list_alt}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blueGrey),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.blueGrey,
            ),
          ),
          const Expanded(child: Divider(indent: 10, thickness: 1)),
        ],
      ),
    );
  }

  Future<void> _checkCodigoAndFillName() async {
    final codigo = codigoCtrl.text.trim();
    setState(() {
      _touchedCode = true;
    });
    if (codigo.isEmpty) {
      setState(() {
        _codeValid = false;
        nombreCtrl.text = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un código para validar.')),
      );
      return;
    }

    setState(() {
      _checkingCode = true;
    });

    try {
      final uri = Uri.parse(_nombreServiceUrl);
      final payload = {
        "It_Materiales": [
          {"material": codigo},
        ],
      };
      final r = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (r.statusCode >= 200 && r.statusCode < 300) {
        final Map<String, dynamic> data = jsonDecode(r.body);
        final List mats = (data['Materiales'] ?? []) as List;
        if (mats.isEmpty) {
          setState(() {
            _codeValid = false;
            nombreCtrl.text = '';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Código no encontrado en el servicio externo.'),
            ),
          );
        } else {
          final modelo = (mats.first['modelo'] ?? '').toString();
          setState(() {
            _codeValid = modelo.isNotEmpty;
            nombreCtrl.text = modelo;
          });
          if (modelo.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('El servicio devolvió un nombre vacío.'),
              ),
            );
          }
        }
      } else {
        setState(() {
          _codeValid = false;
          nombreCtrl.text = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error consultando servicio (${r.statusCode}).'),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _codeValid = false;
        nombreCtrl.text = '';
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Fallo de red: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _checkingCode = false;
        });
      }
    }
  }

  Widget buildGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, c) {
        final two = c.maxWidth > 620;
        final double gap = 10;
        final double colW = two ? (c.maxWidth - gap) / 2 : c.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: children
              .map((w) => SizedBox(width: colW, child: w))
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasEmptyCatalog =
        widget.catalogos.isEmpty ||
        widget.catalogos.values.any((l) => l.isEmpty);

    final ambitoItems = _itemsFromUnique('ambito');
    final categoriaItems = _itemsFromUnique('categoria');
    final usoItems = _itemsFromUnique('uso');
    final componenteItems = _itemsFromUnique('componente');
    final categoriaMpItems = _itemsFromUnique('categoriaMp');
    final proveedorItems = _itemsFromUnique('proveedor');
    final unidadItems = _itemsFromUnique('unidad');
    final ensayoItems = _itemsFromUnique('ensayo');
    final normaRefItems = _itemsFromUnique('normaRefencial');
    final estatusItems = _itemsFromUnique('estatus');

    ambitoSel = _safeValue(ambitoSel, ambitoItems);
    categoriaSel = _safeValue(categoriaSel, categoriaItems);
    usoSel = _safeValue(usoSel, usoItems);
    componenteSel = _safeValue(componenteSel, componenteItems);
    categoriaMpSel = _safeValue(categoriaMpSel, categoriaMpItems);
    proveedorSel = _safeValue(proveedorSel, proveedorItems);
    unidadSel = _safeValue(unidadSel, unidadItems);
    ensayoSel = _safeValue(ensayoSel, ensayoItems);
    normaRefSel = _safeValue(normaRefSel, normaRefItems);
    estatusSel = _safeValue(estatusSel, estatusItems);

    Widget _codigoSuffix() {
      if (_checkingCode) {
        return const Padding(
          padding: EdgeInsets.all(10.0),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      }
      return IconButton(
        tooltip: 'Validar código',
        icon: const Icon(Icons.search),
        onPressed: _checkCodigoAndFillName,
      );
    }

    String? _nombreHelper;
    if (_isCreating) {
      if (!_touchedCode) {
        _nombreHelper = 'Se llenará automáticamente al validar el código.';
      } else if (_touchedCode && !_codeValid) {
        _nombreHelper = 'Código no válido / no encontrado.';
      } else if (_codeValid) {
        _nombreHelper = 'Nombre obtenido del servicio externo.';
      }
    } else {
      _nombreHelper = 'Nombre sincronizado desde servicio externo.';
    }

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      titlePadding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
      title: Row(
        children: [
          Icon(
            _isCreating ? Icons.add_box : Icons.edit,
            color: Colors.blueGrey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _isCreating ? 'Agregar Materioteca' : 'Editar Materioteca',
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          if (widget.onRetryCatalogs != null)
            IconButton(
              tooltip: 'Reintentar catálogos',
              onPressed: widget.onRetryCatalogs,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                if (hasEmptyCatalog)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Algunos catálogos no devolvieron datos. '
                      'Verifica endpoints o pulsa “Reintentar”. ${widget.catalogError ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),

                _sectionTitle('Identificación', icon: Icons.badge),
                buildGrid([
                  TextFormField(
                    controller: codigoCtrl,
                    enabled: _isCreating,
                    decoration: _dec('Código', suffix: _codigoSuffix()),
                    onFieldSubmitted: (_) => _checkCodigoAndFillName(),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  TextFormField(
                    controller: nombreCtrl,
                    readOnly: true,
                    decoration: _dec(
                      'Nombre',
                      hint: 'Autocompletado desde servicio',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Nombre no disponible. Valida el código.';
                      }
                      return null;
                    },
                  ),
                ]),

                _sectionTitle('Clasificación', icon: Icons.category),
                buildGrid([
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: ambitoSel,
                    items: ambitoItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => ambitoSel = v)
                        : null,
                    decoration: _dec('Ámbito', hint: 'Selecciona un ámbito'),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: categoriaSel,
                    items: categoriaItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => categoriaSel = v)
                        : null,
                    decoration: _dec(
                      'Categoría',
                      hint: 'Selecciona una categoría',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: usoSel,
                    items: usoItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => usoSel = v)
                        : null,
                    decoration: _dec('Uso', hint: 'Selecciona un uso'),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: componenteSel,
                    items: componenteItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => componenteSel = v)
                        : null,
                    decoration: _dec(
                      'Componente',
                      hint: 'Selecciona un componente',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: categoriaMpSel,
                    items: categoriaMpItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => categoriaMpSel = v)
                        : null,
                    decoration: _dec(
                      'Categoría MP',
                      hint: 'Selecciona una categoría MP',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: proveedorSel,
                    items: proveedorItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => proveedorSel = v)
                        : null,
                    decoration: _dec(
                      'Proveedor',
                      hint: 'Selecciona un proveedor',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: unidadSel,
                    items: unidadItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => unidadSel = v)
                        : null,
                    decoration: _dec(
                      'Unidad de medida',
                      hint: 'Selecciona una unidad',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: estatusSel,
                    items: estatusItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => estatusSel = v)
                        : null,
                    decoration: _dec('Estatus', hint: 'Selecciona un estatus'),
                  ),
                ]),

                _sectionTitle('Normativas y Ensayos', icon: Icons.rule),
                buildGrid([
                  TextFormField(
                    controller: normaCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Norma'),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: ensayoSel,
                    items: ensayoItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => ensayoSel = v)
                        : null,
                    decoration: _dec(
                      'Ensayo prueba',
                      hint: 'Selecciona un ensayo',
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: normaRefSel,
                    items: normaRefItems,
                    onChanged: _fieldsEnabled
                        ? (v) => setState(() => normaRefSel = v)
                        : null,
                    decoration: _dec(
                      'Norma referenciada actualizada',
                      hint: 'Selecciona una norma',
                    ),
                  ),
                  TextFormField(
                    controller: umbCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('UMB'),
                  ),
                ]),

                _sectionTitle('Detalles Técnicos', icon: Icons.description),
                buildGrid([
                  TextFormField(
                    controller: composicionCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Composición'),
                  ),
                  TextFormField(
                    controller: anioCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Año'),
                    keyboardType: TextInputType.number,
                  ),
                  TextFormField(
                    controller: requisitoCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Requisito'),
                    maxLines: 2,
                  ),
                  TextFormField(
                    controller: observacionesCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Observaciones'),
                    maxLines: 2,
                  ),
                  TextFormField(
                    controller: aplicaCertificadoCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Aplica Certificado'),
                  ),
                  TextFormField(
                    controller: manualCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Manual'),
                  ),
                  TextFormField(
                    controller: herramientasCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Herramientas'),
                  ),
                  TextFormField(
                    controller: normaDisponibleCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Norma Disponible'),
                  ),
                  TextFormField(
                    controller: planControlCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Plan de Control'),
                  ),
                  TextFormField(
                    controller: fechaCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Fecha (YYYY-MM-DD)'),
                  ),
                  TextFormField(
                    controller: requisitoFichaCtrl,
                    enabled: _fieldsEnabled,
                    decoration: _dec('Requisito Ficha'),
                  ),
                ]),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _nombreHelper ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isCreating
                            ? (_codeValid ? Colors.green : Colors.red)
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.save),
          onPressed: () {
            if (_isCreating && !_codeValid) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Valida el código antes de guardar.'),
                ),
              );
              return;
            }
            if (_formKey.currentState!.validate()) {
              final nuevo = Materioteca(
                ambito: ambitoSel ?? '',
                categoria: categoriaSel ?? '',
                uso: usoSel ?? '',
                componente: componenteSel ?? '',
                categoriaMp: categoriaMpSel ?? '',
                proveedor: proveedorSel ?? '',
                unidad: unidadSel ?? '',
                ensayo: ensayoSel ?? '',
                normaRefencial: normaRefSel ?? '',
                estatus: estatusSel ?? '',
                codigo: codigoCtrl.text.trim(),
                nombre: nombreCtrl.text.trim(),
                norma: normaCtrl.text.trim(),
                umb: umbCtrl.text.trim(),
                composicion: composicionCtrl.text.trim(),
                anio: anioCtrl.text.trim(),
                requisito: requisitoCtrl.text.trim(),
                observaciones: observacionesCtrl.text.trim(),
                aplicaCertificado: aplicaCertificadoCtrl.text.trim(),
                manual: manualCtrl.text.trim(),
                herramientas: herramientasCtrl.text.trim(),
                normaDisponible: normaDisponibleCtrl.text.trim(),
                planControl: planControlCtrl.text.trim(),
                fecha: fechaCtrl.text.trim(),
                requisitoFicha: requisitoFichaCtrl.text.trim(),
              );
              Navigator.pop(context, nuevo);
            }
          },
          label: const Text('Guardar'),
        ),
      ],
    );
  }
}
