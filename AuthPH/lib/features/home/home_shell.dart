import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mavis/core/state/app_providers.dart';
import 'package:mavis/features/capture/capture_screen.dart';
import 'package:mavis/features/settings/settings_screen.dart';
import 'package:mavis/features/vault/vault_screen.dart';
import 'package:mavis/features/verify/verify_screen.dart';
import 'package:mavis/ui/widgets/status_badges.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final activeKey = ref.watch(appBootstrapProvider).activeKey;
    final showSoftwareBanner = activeKey != null && !activeKey.hardwareBacked;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (showSoftwareBanner)
              SoftwareKeyBanner(
                onTap: () => setState(() => _selectedIndex = 3),
              ),
            Expanded(
              child: switch (_selectedIndex) {
                0 => const CaptureScreen(),
                1 => const VerifyScreen(),
                2 => VaultScreen(
                    onGoToCapture: () => setState(() => _selectedIndex = 0),
                  ),
                _ => const SettingsScreen(),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE4E4E7))),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.camera_alt_outlined),
              selectedIcon: Icon(Icons.camera_alt_rounded),
              label: 'Capture',
            ),
            NavigationDestination(
              icon: Icon(Icons.verified_user_outlined),
              selectedIcon: Icon(Icons.verified_user_rounded),
              label: 'Verify',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_library_outlined),
              selectedIcon: Icon(Icons.photo_library_rounded),
              label: 'Vault',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
