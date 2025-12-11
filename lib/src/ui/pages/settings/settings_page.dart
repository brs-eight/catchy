import 'package:catchy/src/ui/pages/main/controllers/theme/theme_cubit.dart';
import 'package:catchy/src/ui/pages/main/controllers/font/font_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.read<ThemeCubit>();
    final fontCubit = context.read<FontCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          _buildSectionHeader(context, 'THEME'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theme Mode',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<ThemeCubit, ThemeState>(
                    builder: (context, state) {
                      return SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('LIGHT'),
                            icon: Icon(Icons.light_mode),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('DARK'),
                            icon: Icon(Icons.dark_mode),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('SYSTEM'),
                            icon: Icon(Icons.brightness_auto),
                          ),
                        ],
                        selected: {state.themeMode},
                        onSelectionChanged: (Set<ThemeMode> newSelection) {
                          themeCubit.setThemeMode(newSelection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Font Section
          _buildSectionHeader(context, 'FONT'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Font Family',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<FontCubit, FontState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          _buildFontOption(
                            context,
                            fontCubit,
                            'Courier New',
                            'Courier New',
                            state.fontFamily == 'Courier New',
                          ),
                          const SizedBox(height: 8),
                          _buildFontOption(
                            context,
                            fontCubit,
                            'Consolas',
                            'Consolas',
                            state.fontFamily == 'Consolas',
                          ),
                          const SizedBox(height: 8),
                          _buildFontOption(
                            context,
                            fontCubit,
                            'Monaco',
                            'Monaco',
                            state.fontFamily == 'Monaco',
                          ),
                          const SizedBox(height: 8),
                          _buildFontOption(
                            context,
                            fontCubit,
                            'Roboto Mono',
                            'RobotoMono',
                            state.fontFamily == 'RobotoMono',
                          ),
                          const SizedBox(height: 8),
                          _buildFontOption(
                            context,
                            fontCubit,
                            'Default',
                            '',
                            state.fontFamily.isEmpty,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // App Info Section
          _buildSectionHeader(context, 'APP INFO'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(context, 'App Name', 'Catchy VPN'),
                  const Divider(),
                  _buildInfoRow(context, 'Version', '0.1.0'),
                  const Divider(),
                  _buildInfoRow(context, 'Style', 'HACKER MODE'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildFontOption(
    BuildContext context,
    FontCubit fontCubit,
    String displayName,
    String fontFamily,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => fontCubit.setFontFamily(fontFamily),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(4),
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayName,
                style: TextStyle(
                  fontFamily: fontFamily.isEmpty ? null : fontFamily,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
