import 'package:flutter/material.dart';
import 'services/users_service.dart';

class UsersPage extends StatefulWidget {
  final bool canEdit;     // viene desde HomePage
  final String userCode;  // usuario en sesión (para marcarlo)

  const UsersPage({super.key, required this.canEdit, required this.userCode});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _svc = UsersService();
  late Future<List<UserDto>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _svc.getAll();
  }

  Future<void> _reload() async {
    setState(() => _future = _svc.getAll());
    await _future;
  }

  void _snack(String msg, [Color? c]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: c),
    );
  }

  Future<void> _newUser() async {
    if (!widget.canEdit) return;
    final txt = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nuevo administrador"),
        content: TextField(
          controller: txt,
          decoration: const InputDecoration(labelText: "UsuarioCode"),
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Guardar")),
        ],
      ),
    );
    if (ok != true) return;
    final code = txt.text.trim();
    if (code.isEmpty) {
      _snack("Ingresa un código.", Colors.red);
      return;
    }
    setState(() => _busy = true);
    try {
      await _svc.create(code);
      _snack("Creado correctamente.");
      await _reload();
    } catch (e) {
      //_snack(e.toString(), Colors.red);
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _rename(UserDto u) async {
    if (!widget.canEdit) return;
    final txt = TextEditingController(text: u.usuarioCode);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Renombrar código: ${u.usuarioCode}"),
        content: TextField(
          controller: txt,
          decoration: const InputDecoration(labelText: "Nuevo UsuarioCode"),
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Guardar")),
        ],
      ),
    );
    if (ok != true) return;
    final newCode = txt.text.trim();
    if (newCode.isEmpty) {
      _snack("Ingresa un código.", Colors.red);
      return;
    }
    if (newCode == u.usuarioCode) return;

    setState(() => _busy = true);
    try {
      await _svc.rename(u.usuarioCode, newCode);
      _snack("Actualizado correctamente.");
      await _reload();
    } catch (e) {
    //  _snack(e.toString(), Colors.red);
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _delete(UserDto u) async {
    if (!widget.canEdit) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar"),
        content: Text("¿Eliminar el código '${u.usuarioCode}' de administradores?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await _svc.delete(u.usuarioCode);
      _snack("Eliminado correctamente.");
      await _reload();
    } catch (e) {
     // _snack(e.toString(), Colors.red);
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Administradores (UsuariosMaterioteca)"),
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
          if (!widget.canEdit)
            const Padding(
              padding: EdgeInsets.only(right: 12.0),
              child: Icon(Icons.lock_outline),
            ),
        ],
      ),
      floatingActionButton: widget.canEdit
          ? FloatingActionButton.extended(
              onPressed: _busy ? null : _newUser,
              icon: const Icon(Icons.add),
              label: const Text("Agregar"),
            )
          : null,
      body: Stack(
        children: [
          FutureBuilder<List<UserDto>>(
            future: _future,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text("Error: ${snap.error}"));
              }
              final data = snap.data ?? [];
              if (data.isEmpty) {
                return const Center(child: Text("No hay administradores registrados."));
              }

              return ListView.separated(
                itemCount: data.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final u = data[i];
                  final tile = ListTile(
                    title: Text(u.usuarioCode),
                    subtitle: Text(
                      u.usuarioCode == widget.userCode ? "Tú (sesión actual)" : "Administrador",
                    ),
                    trailing: widget.canEdit
                        ? Wrap(
                            children: [
                              IconButton(
                                tooltip: "Renombrar",
                                icon: const Icon(Icons.edit),
                                onPressed: _busy ? null : () => _rename(u),
                              ),
                              IconButton(
                                tooltip: "Eliminar",
                                icon: const Icon(Icons.delete),
                                onPressed: _busy ? null : () => _delete(u),
                              ),
                            ],
                          )
                        : null,
                    onTap: widget.canEdit
                        ? () => _rename(u)
                        : () => _snack("Solo lectura. No tienes permisos para editar."),
                  );

                  if (!widget.canEdit) return tile;

                  return Dismissible(
                    key: ValueKey("user_${u.usuarioCode}"),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      await _delete(u);
                      return false; // manejado arriba
                    },
                    child: tile,
                  );
                },
              );
            },
          ),
          if (_busy)
            Container(
              color: Colors.black.withOpacity(0.08),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
