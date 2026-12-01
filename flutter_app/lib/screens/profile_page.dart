import 'package:flutter/material.dart';
import '../config.dart';
import '../models/media.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import '../services/soap_service.dart';
import '../theme.dart';
import 'login_screen.dart';

class ProfilePage extends StatefulWidget {
  final String email;
  const ProfilePage({super.key, required this.email});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<SavedMedia> all = [];
  SoapStats? soap; // statistiques calculées par le service SOAP

  @override
  void initState() {
    super.initState();
    libraryChanged.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    libraryChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    var data = all;
    try {
      data = await LibraryService.list(widget.email);
    } on ApiException catch (_) {
      // on garde les données précédentes
    }
    SoapStats? s;
    if (useBackend) {
      try {
        s = await SoapService.fetch();
      } catch (_) {
        s = null; // repli sur le calcul local
      }
    }
    if (!mounted) return;
    setState(() {
      all = data;
      soap = s;
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: Text(widget.email),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Déconnexion')),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    final s = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: s.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withAlpha(40),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Text(label, style: TextStyle(color: s.outline, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final sm = soap;

    int count(String st) {
      if (sm != null) {
        return st == Status.avoir
            ? sm.avoir
            : (st == Status.encours ? sm.encours : sm.vu);
      }
      return all.where((e) => e.status == st).length;
    }

    final rated = all.where((e) => e.rating > 0).toList();
    final String avg;
    if (sm != null) {
      avg = sm.noteMoyenne > 0 ? sm.noteMoyenne.toStringAsFixed(1) : '—';
    } else {
      avg = rated.isEmpty
          ? '—'
          : (rated.fold<int>(0, (a, e) => a + e.rating) / rated.length)
              .toStringAsFixed(1);
    }

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: s.primaryContainer,
                  child: Text(
                    widget.email.isEmpty ? '?' : widget.email[0].toUpperCase(),
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: s.onPrimaryContainer),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(widget.email,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600)),
              ),
              if (sm != null && sm.niveau.isNotEmpty) ...[
                const SizedBox(height: 6),
                Center(
                  child: Chip(
                    avatar: const Icon(Icons.movie_filter_rounded, size: 18),
                    label: Text(sm.niveau),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text('Mes statistiques',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                sm != null
                    ? 'Calculées par le service SOAP StatistiquesFilms'
                    : (useBackend
                        ? 'Service SOAP indisponible : calcul local'
                        : 'Calcul local'),
                style: TextStyle(color: s.outline, fontSize: 12),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.1,
                children: [
                  _stat('À voir', '${count(Status.avoir)}',
                      Status.icon(Status.avoir), Status.color(Status.avoir)),
                  _stat('En cours', '${count(Status.encours)}',
                      Status.icon(Status.encours), Status.color(Status.encours)),
                  _stat('Vus', '${count(Status.vu)}', Status.icon(Status.vu),
                      Status.color(Status.vu)),
                  _stat('Note moyenne', avg, Icons.star_rounded, Colors.amber),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                color: s.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode sombre'),
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (_) => toggleTheme(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
