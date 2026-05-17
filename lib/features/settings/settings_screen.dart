import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/theme_provider.dart';
import '../../database/local_database.dart';
import '../../providers/local_database_provider.dart';  

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final database = ref.watch(localDatabaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Appearance
          _buildSectionHeader('Apparence'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mode sombre'),
                  subtitle: const Text('Activer le thème sombre'),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).setThemeMode(
                      value ? ThemeMode.dark : ThemeMode.light,
                    );
                  },
                ),
                ListTile(
                  title: const Text('Couleur d\'accent'),
                  subtitle: const Text('Personnaliser les couleurs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Show color picker
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Study Preferences
          _buildSectionHeader('Préférences d\'étude'),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Durée Pomodoro'),
                  subtitle: const Text('25 minutes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Show duration picker
                  },
                ),
                ListTile(
                  title: const Text('Durée pause courte'),
                  subtitle: const Text('5 minutes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Show duration picker
                  },
                ),
                ListTile(
                  title: const Text('Sessions avant longue pause'),
                  subtitle: const Text('4 sessions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Show counter picker
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Notifications
          _buildSectionHeader('Notifications'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Notifications'),
                  subtitle: const Text('Recevoir des rappels'),
                  value: database.getSetting('notificationsEnabled', defaultValue: true),
                  onChanged: (value) {
                    database.setSetting('notificationsEnabled', value);
                  },
                ),
                SwitchListTile(
                  title: const Text('Rappels de révision'),
                  subtitle: const Text('Notifications pour les sessions d\'étude'),
                  value: database.getSetting('reviewReminders', defaultValue: true),
                  onChanged: (value) {
                    database.setSetting('reviewReminders', value);
                  },
                ),
                SwitchListTile(
                  title: const Text('Alertes examen'),
                  subtitle: const Text('Notifications avant les examens'),
                  value: database.getSetting('examAlerts', defaultValue: true),
                  onChanged: (value) {
                    database.setSetting('examAlerts', value);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Data
          _buildSectionHeader('Données'),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup),
                  title: const Text('Sauvegarde'),
                  subtitle: const Text('Synchroniser avec le cloud'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Backup
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Restaurer'),
                  subtitle: const Text('Restaurer depuis une sauvegarde'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Restore
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: AppTheme.accentColor),
                  title: const Text('Effacer toutes les données'),
                  subtitle: const Text('Cette action est irréversible'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Confirm and delete
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // About
          _buildSectionHeader('À propos'),
          GlassCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Version'),
                  subtitle: const Text('1.0.0'),
                ),
                ListTile(
                  title: const Text('Développeur'),
                  subtitle: const Text('StudyMaster Team'),
                ),
                ListTile(
                  title: const Text('Licence'),
                  subtitle: const Text('MIT License'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }
}