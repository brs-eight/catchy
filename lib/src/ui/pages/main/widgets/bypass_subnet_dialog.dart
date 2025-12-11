import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/widgets/animated_fade_in.dart';
import 'package:catchy/src/ui/widgets/animated_scale_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BypassSubnetDialog extends StatelessWidget {
  final List<String> currentSubnets;

  const BypassSubnetDialog({
    super.key,
    required this.currentSubnets,
  });

  static void show(BuildContext context, List<String> currentSubnets) {
    showDialog(
      context: context,
      builder: (dialogContext) => BypassSubnetDialog(
        currentSubnets: currentSubnets,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(
      text: currentSubnets.join('\n'),
    );
    final cubit = context.read<HomePageCubit>();

    return AnimatedScaleIn(
      beginScale: 0.8,
      duration: const Duration(milliseconds: 250),
      child: Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedFadeIn(
                delay: const Duration(milliseconds: 50),
                child: Text(
                  'BYPASS SUBNETS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        letterSpacing: 2.0,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedFadeIn(
                delay: const Duration(milliseconds: 100),
                child: Text(
                  'Enter subnets to bypass (one per line):',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedFadeIn(
                delay: const Duration(milliseconds: 150),
                child: TextFormField(
                  controller: controller,
                  maxLines: 8,
                  minLines: 5,
                  style: const TextStyle(
                    fontFamily: 'Courier New',
                    fontSize: 12,
                  ),
                  decoration: const InputDecoration(
                    hintText: '192.168.1.0/24\n10.0.0.0/8',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedFadeIn(
                delay: const Duration(milliseconds: 200),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        controller.dispose();
                        Navigator.of(context).pop();
                      },
                      child: const Text('CANCEL'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final subnets = controller.text.trim().split('\n');
                        final filteredSubnets = subnets.isNotEmpty &&
                                subnets.first.isEmpty
                            ? <String>[]
                            : subnets;
                        cubit.updateBypassSubnets(filteredSubnets);
                        controller.dispose();
                        Navigator.of(context).pop();
                      },
                      child: const Text('SUBMIT'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
