import 'package:flutter/material.dart';

import '../../shared/presentation/placeholder_tab.dart';
import '../../shared/presentation/user_app_bar.dart';
import 'doctor_attendances_screen.dart';
import 'doctor_notes_screen.dart';
import 'doctor_profile_screen.dart';
import 'widgets/attend_patient_picker.dart';

/// Casa do médico — navegação por abas (design: Agenda, Pacientes, Notas,
/// Perfil). As notas ficam SÓ no dispositivo (ver README › privacidade).
class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  int _index = 0;

  static const _titles = [
    ('Meus atendimentos', 'Agenda do dia'),
    ('Pacientes', 'Buscar e visualizar'),
    ('Minhas notas', 'Só neste dispositivo'),
    ('Configurações', 'Perfil e localização'),
  ];

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _titles[_index];
    return Scaffold(
      appBar: UserAppBar(title: title, subtitle: subtitle),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () => showAttendPatientPicker(context),
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('Atender'),
            )
          : null,
      body: IndexedStack(
        index: _index,
        children: const [
          DoctorAttendancesScreen(),
          PlaceholderTab(
            icon: Icons.search,
            title: 'Pacientes',
            description:
                'Ficha do paciente, respostas dos formulários e histórico de dor.',
          ),
          DoctorNotesScreen(),
          DoctorProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Agenda'),
          NavigationDestination(
              icon: Icon(Icons.search),
              label: 'Pacientes'),
          NavigationDestination(
              icon: Icon(Icons.lock_outline),
              selectedIcon: Icon(Icons.lock),
              label: 'Notas'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Config'),
        ],
      ),
    );
  }
}
