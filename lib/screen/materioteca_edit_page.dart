
import 'package:flutter/material.dart';
import 'home_page.dart';


class MateriotecaEditPage extends StatefulWidget {
  final Materioteca item;

  final Map<String, List<RefItem>> catalogos;

  const MateriotecaEditPage({
    super.key,
    required this.item,
    required this.catalogos,
  });

  @override
  State<MateriotecaEditPage> createState() => _MateriotecaEditPageState();
}

class _MateriotecaEditPageState extends State<MateriotecaEditPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers texto (todo editable menos código)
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

  // Selecciones catálogos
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

  @override
  void initState() {
    super.initState();
    final it = widget.item;

    codigoCtrl            = TextEditingController(text: it.codigo); // readOnly
    nombreCtrl            = TextEditingController(text: it.nombre);
    normaCtrl             = TextEditingController(text: it.norma);
    umbCtrl               = TextEditingController(text: it.umb);
    composicionCtrl       = TextEditingController(text: it.composicion);
    anioCtrl              = TextEditingController(text: it.anio);
    requisitoCtrl         = TextEditingController(text: it.requisito);
    observacionesCtrl     = TextEditingController(text: it.observaciones);
    aplicaCertificadoCtrl = TextEditingController(text: it.aplicaCertificado);
    manualCtrl            = TextEditingController(text: it.manual);
    herramientasCtrl      = TextEditingController(text: it.herramientas);
    normaDisponibleCtrl   = TextEditingController(text: it.normaDisponible);
    planControlCtrl       = TextEditingController(text: it.planControl);
    fechaCtrl             = TextEditingController(text: it.fecha);
    requisitoFichaCtrl    = TextEditingController(text: it.requisitoFicha);

    // Set inicial de combos (si no existe en items, luego se sanea con _safeValue)
    ambitoSel      = _emptyToNull(it.ambito);
    categoriaSel   = _emptyToNull(it.categoria);
    usoSel         = _emptyToNull(it.uso);
    componenteSel  = _emptyToNull(it.componente);
    categoriaMpSel = _emptyToNull(it.categoriaMp);
    proveedorSel   = _emptyToNull(it.proveedor);
    unidadSel      = _emptyToNull(it.unidad);
    ensayoSel      = _emptyToNull(it.ensayo);
    normaRefSel    = _emptyToNull(it.normaRefencial);
    estatusSel     = _emptyToNull(it.estatus);
  }

  String? _emptyToNull(String v) => v.trim().isEmpty ? null : v;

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

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  // Convierte la lista del catálogo a DropdownItems y siempre asegura placeholder al inicio
  List<DropdownMenuItem<String>> _itemsFrom(String key) {
    final list = List<RefItem>.from(widget.catalogos[key] ?? const <RefItem>[]);
    // placeholder
    final hasPH = list.any((e) => e.id == 0 || e.descripcion.trim().toLowerCase().contains('seleccione'));
    if (!hasPH) {
      list.insert(0, RefItem(id: 0, descripcion: '-- Seleccione una opción --'));
    }
    return list
        .map((e) => DropdownMenuItem<String>(
              value: e.descripcion,
              child: Text(e.descripcion, overflow: TextOverflow.ellipsis),
            ))
        .toList();
  }

  // Si el value no está presente en items, vuelve null para no romper el dropdown
  String? _safeValue(String? value, List<DropdownMenuItem<String>> items) {
    if (value == null) return null;
    return items.any((i) => i.value == value) ? value : null;
  }

  // Layout sin GridView (evita overflows dentro de scrolls/diálogos)
  Widget buildGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, c) {
        final two = c.maxWidth > 620;
        final double gap = 10;
        final double colW = two ? (c.maxWidth - gap) / 2 : c.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: children.map((w) => SizedBox(width: colW, child: w)).toList(),
        );
      },
    );
  }

  Widget _sectionTitle(String text, {IconData icon = Icons.list_alt}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blueGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.blueGrey),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  void _guardar() {
    if (_formKey.currentState?.validate() != true) return;

    final actualizado = Materioteca(
      // Combos (cadenas)
      ambito         : ambitoSel ?? '',
      categoria      : categoriaSel ?? '',
      uso            : usoSel ?? '',
      componente     : componenteSel ?? '',
      categoriaMp    : categoriaMpSel ?? '',
      proveedor      : proveedorSel ?? '',
      unidad         : unidadSel ?? '',
      ensayo         : ensayoSel ?? '',
      normaRefencial : normaRefSel ?? '',
      estatus        : estatusSel ?? '',
      // Texto
      codigo         : widget.item.codigo, // 🔒 NO editable
      nombre         : nombreCtrl.text.trim(),
      norma          : normaCtrl.text.trim(),
      umb            : umbCtrl.text.trim(),
      composicion    : composicionCtrl.text.trim(),
      anio           : anioCtrl.text.trim(),
      requisito      : requisitoCtrl.text.trim(),
      observaciones  : observacionesCtrl.text.trim(),
      aplicaCertificado: aplicaCertificadoCtrl.text.trim(),
      manual         : manualCtrl.text.trim(),
      herramientas   : herramientasCtrl.text.trim(),
      normaDisponible: normaDisponibleCtrl.text.trim(),
      planControl    : planControlCtrl.text.trim(),
      fecha          : fechaCtrl.text.trim(),
      requisitoFicha : requisitoFichaCtrl.text.trim(),
    );

    Navigator.pop(context, actualizado);
  }

  @override
  Widget build(BuildContext context) {
    // Prepara items y sanea values para evitar overflow/mismatch
    final ambitoItems         = _itemsFrom('ambito');
    final categoriaItems      = _itemsFrom('categoria');
    final usoItems            = _itemsFrom('uso');
    final componenteItems     = _itemsFrom('componente');
    final categoriaMpItems    = _itemsFrom('categoriaMp');
    final proveedorItems      = _itemsFrom('proveedor');
    final unidadItems         = _itemsFrom('unidad');
    final ensayoItems         = _itemsFrom('ensayo');
    final normaRefItems       = _itemsFrom('normaRefencial');
    final estatusItems        = _itemsFrom('estatus');

    ambitoSel      = _safeValue(ambitoSel, ambitoItems);
    categoriaSel   = _safeValue(categoriaSel, categoriaItems);
    usoSel         = _safeValue(usoSel, usoItems);
    componenteSel  = _safeValue(componenteSel, componenteItems);
    categoriaMpSel = _safeValue(categoriaMpSel, categoriaMpItems);
    proveedorSel   = _safeValue(proveedorSel, proveedorItems);
    unidadSel      = _safeValue(unidadSel, unidadItems);
    ensayoSel      = _safeValue(ensayoSel, ensayoItems);
    normaRefSel    = _safeValue(normaRefSel, normaRefItems);
    estatusSel     = _safeValue(estatusSel, estatusItems);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Materioteca'),
        actions: [
          IconButton(
            tooltip: 'Guardar',
            icon: const Icon(Icons.save),
            onPressed: _guardar,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            // ancho acotado para desktop/tablet, full en móvil
            final maxW = c.maxWidth > 860 ? 860.0 : c.maxWidth;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _sectionTitle('Identificación', icon: Icons.badge),
                        buildGrid([
                          TextFormField(
                            controller: codigoCtrl,
                            enabled: false, // 🔒 no editable
                            decoration: _dec('Código'),
                          ),
                          TextFormField(
                            controller: nombreCtrl,
                            decoration: _dec('Nombre'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                          ),
                        ]),

                        _sectionTitle('Clasificación', icon: Icons.category),
                        buildGrid([
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: ambitoSel,
                            items: ambitoItems,
                            onChanged: (v) => setState(() => ambitoSel = v),
                            decoration: _dec('Ámbito', hint: 'Selecciona un ámbito'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: categoriaSel,
                            items: categoriaItems,
                            onChanged: (v) => setState(() => categoriaSel = v),
                            decoration: _dec('Categoría', hint: 'Selecciona una categoría'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: usoSel,
                            items: usoItems,
                            onChanged: (v) => setState(() => usoSel = v),
                            decoration: _dec('Uso', hint: 'Selecciona un uso'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: componenteSel,
                            items: componenteItems,
                            onChanged: (v) => setState(() => componenteSel = v),
                            decoration: _dec('Componente', hint: 'Selecciona un componente'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: categoriaMpSel,
                            items: categoriaMpItems,
                            onChanged: (v) => setState(() => categoriaMpSel = v),
                            decoration: _dec('Categoría MP', hint: 'Selecciona una categoría MP'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: proveedorSel,
                            items: proveedorItems,
                            onChanged: (v) => setState(() => proveedorSel = v),
                            decoration: _dec('Proveedor', hint: 'Selecciona un proveedor'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: unidadSel,
                            items: unidadItems,
                            onChanged: (v) => setState(() => unidadSel = v),
                            decoration: _dec('Unidad de medida', hint: 'Selecciona una unidad'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: estatusSel,
                            items: estatusItems,
                            onChanged: (v) => setState(() => estatusSel = v),
                            decoration: _dec('Estatus', hint: 'Selecciona un estatus'),
                          ),
                        ]),

                        _sectionTitle('Normativas y Ensayos', icon: Icons.rule),
                        buildGrid([
                          TextFormField(controller: normaCtrl, decoration: _dec('Norma')),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: ensayoSel,
                            items: ensayoItems,
                            onChanged: (v) => setState(() => ensayoSel = v),
                            decoration: _dec('Ensayo prueba', hint: 'Selecciona un ensayo'),
                          ),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: normaRefSel,
                            items: normaRefItems,
                            onChanged: (v) => setState(() => normaRefSel = v),
                            decoration: _dec('Norma referenciada actualizada', hint: 'Selecciona una norma'),
                          ),
                          TextFormField(controller: umbCtrl, decoration: _dec('UMB')),
                        ]),

                        _sectionTitle('Detalles Técnicos', icon: Icons.description),
                        buildGrid([
                          TextFormField(controller: composicionCtrl, decoration: _dec('Composición')),
                          TextFormField(controller: anioCtrl, decoration: _dec('Año'), keyboardType: TextInputType.number),
                          TextFormField(controller: requisitoCtrl, decoration: _dec('Requisito'), maxLines: 2),
                          TextFormField(controller: observacionesCtrl, decoration: _dec('Observaciones'), maxLines: 2),
                          TextFormField(controller: aplicaCertificadoCtrl, decoration: _dec('Aplica Certificado')),
                          TextFormField(controller: manualCtrl, decoration: _dec('Manual')),
                          TextFormField(controller: herramientasCtrl, decoration: _dec('Herramientas')),
                          TextFormField(controller: normaDisponibleCtrl, decoration: _dec('Norma Disponible')),
                          TextFormField(controller: planControlCtrl, decoration: _dec('Plan de Control')),
                          TextFormField(controller: fechaCtrl, decoration: _dec('Fecha (YYYY-MM-DD)')),
                          TextFormField(controller: requisitoFichaCtrl, decoration: _dec('Requisito Ficha')),
                        ]),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(Icons.close),
                                label: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _guardar,
                                icon: const Icon(Icons.save),
                                label: const Text('Guardar'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
