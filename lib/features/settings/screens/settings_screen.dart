import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/app_settings.dart';
import '../../../core/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const _SectionHeader('Apariencia'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Tema'),
            subtitle: Text(_themeModeLabel(settings.themeMode)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeDialog(context, notifier, settings.themeMode),
          ),
          const Divider(indent: 16, endIndent: 16),
          const _SectionHeader('Galería'),
          ListTile(
            leading: const Icon(Icons.grid_view_outlined),
            title: const Text('Columnas en la grilla'),
            subtitle: Text('${settings.gridColumnCount} columnas'),
            trailing: SizedBox(
              width: 180,
              child: Slider(
                value: settings.gridColumnCount.toDouble(),
                min: 2,
                max: 4,
                divisions: 2,
                label: '${settings.gridColumnCount}',
                onChanged: (v) => notifier.setGridColumnCount(v.round()),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.sort_outlined),
            title: const Text('Ordenar por'),
            subtitle: Text(settings.sortOrder.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                _showSortOrderDialog(context, notifier, settings.sortOrder),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.play_circle_outline),
            title: const Text('Mostrar indicador de video'),
            subtitle: const Text(
                'Muestra ícono y duración en miniaturas de video'),
            value: settings.showVideoIndicator,
            onChanged: notifier.setShowVideoIndicator,
          ),
          const Divider(indent: 16, endIndent: 16),
          const _SectionHeader('Seguridad'),
          SwitchListTile(
            secondary: const Icon(Icons.warning_amber_outlined),
            title: const Text('Confirmar al eliminar'),
            subtitle: const Text('Pide confirmación antes de eliminar'),
            value: settings.confirmOnDelete,
            onChanged: notifier.setConfirmOnDelete,
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Pinaco v1.0.0',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Sistema';
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
    }
  }

  Future<void> _showThemeDialog(
    BuildContext context,
    SettingsNotifier notifier,
    ThemeMode current,
  ) async {
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Tema'),
        children: [
          RadioGroup<ThemeMode>(
            groupValue: current,
            onChanged: (v) { if (v != null) Navigator.pop(ctx, v); },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: ThemeMode.values
                  .map((mode) => RadioListTile<ThemeMode>(
                        title: Text(_themeModeLabel(mode)),
                        value: mode,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      await notifier.setThemeMode(selected);
    }
  }

  Future<void> _showSortOrderDialog(
    BuildContext context,
    SettingsNotifier notifier,
    MediaSortOrder current,
  ) async {
    final selected = await showDialog<MediaSortOrder>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ordenar por'),
        children: [
          RadioGroup<MediaSortOrder>(
            groupValue: current,
            onChanged: (v) { if (v != null) Navigator.pop(ctx, v); },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: MediaSortOrder.values
                  .map((order) => RadioListTile<MediaSortOrder>(
                        title: Text(order.label),
                        value: order,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      await notifier.setSortOrder(selected);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
