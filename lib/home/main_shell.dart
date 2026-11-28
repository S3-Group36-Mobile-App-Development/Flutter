import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../features/authentication/presentation/viewmodels/auth_view_model.dart';
import '../features/profile/presentation/viewmodels/profile_view_model.dart';
import '../features/profile/presentation/views/profile_page.dart';
import '../features/profile/profile_factory.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  final AuthViewModel authViewModel;

  const MainShell({super.key, required this.authViewModel});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const int _tabInicio = 0;
  static const int _tabPerfil = 1;

  int _indice = _tabInicio;
  late final ProfileViewModel _profileViewModel;

  @override
  void initState() {
    super.initState();
    _profileViewModel = buildProfileViewModel(
      authViewModel: widget.authViewModel,
    );
    _profileViewModel.initialize();
  }

  @override
  void dispose() {
    _profileViewModel.dispose();
    super.dispose();
  }

  void _cambiarTab(int indice) {
    if (indice == _indice) return;
    setState(() => _indice = indice);
    if (indice == _tabPerfil) _profileViewModel.onTabVisible();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: IndexedStack(
        index: _indice,
        children: [
          HomePage(authViewModel: widget.authViewModel),
          ProfilePage(viewModel: _profileViewModel),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.all(
            GoogleFonts.livvic(fontSize: 13, color: AppColors.coffe),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: _cambiarTab,
          backgroundColor: AppColors.peach,
          indicatorColor: AppColors.eucalyptus,
          height: 68,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.spa_outlined, color: AppColors.coffe),
              selectedIcon: Icon(Icons.spa, color: AppColors.coffe),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.coffe),
              selectedIcon: Icon(Icons.person, color: AppColors.coffe),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
