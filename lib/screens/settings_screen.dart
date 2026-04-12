import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sync_status.dart';
import '../providers/app_state_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _syncLabel(SyncStatus status) {
    switch (status) {
      case SyncStatus.localOnly:
        return Strings.localDataOnly;
      case SyncStatus.syncing:
        return 'সিঙ্ক চলছে';
      case SyncStatus.synced:
        return 'সিঙ্ক সম্পন্ন';
      case SyncStatus.failed:
        return 'সিঙ্ক ব্যর্থ';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.settings),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Strings.account,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      appState.userLabel ?? 'ডেমো অ্যাকাউন্ট সংযুক্ত নয়',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton(
                          onPressed: appState.isSignedIn
                              ? appState.signOut
                              : appState.signInDemo,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                          ),
                          child: Text(
                            appState.isSignedIn ? 'সাইন আউট' : 'ডেমো সাইন ইন',
                          ),
                        ),
                        ElevatedButton(
                          onPressed: appState.syncNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppTheme.primaryDark,
                            minimumSize: const Size(0, 48),
                          ),
                          child: const Text('সিঙ্ক চেষ্টা করুন'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.sync_outlined),
                      title: const Text(Strings.syncStatus),
                      subtitle: Text(_syncLabel(appState.syncStatus)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.language_outlined),
                      title: const Text(Strings.language),
                      subtitle: Text(
                        appState.locale.languageCode == 'bn'
                            ? Strings.bangla
                            : Strings.english,
                      ),
                      trailing: DropdownButtonHideUnderline(
                        child: DropdownButton<Locale>(
                          value: appState.locale,
                          items: const [
                            DropdownMenuItem(
                              value: Locale('bn'),
                              child: Text(Strings.bangla),
                            ),
                            DropdownMenuItem(
                              value: Locale('en'),
                              child: Text(Strings.english),
                            ),
                          ],
                          onChanged: (locale) {
                            if (locale != null) {
                              context.read<AppStateProvider>().setLocale(locale);
                            }
                          },
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.backup_outlined),
                      title: Text(Strings.backupStatus),
                      subtitle: Text(Strings.syncComingSoon),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.support_agent_outlined),
                      title: Text(Strings.support),
                      subtitle: Text('support@hishab.app'),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text(Strings.about),
                      subtitle: Text('হিসাবের খাতা beta 1.0'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
