import 'package:flutter/material.dart';

import '../../features/onboarding_v2/first_run_coordinator.dart';
import '../../features/spielprofil/spielprofil_draft.dart';
import '../../models/sori_stage_progression.dart';
import '../../motion/transitions.dart';
import '../../services/auth_service.dart';
import '../app_shell.dart';
import 'spielprofil_screen.dart';

/// The legacy gate checkpoint also exists on installations paused between the
/// companion choice and the old animation. Save the draft before acknowledging
/// it so an interrupted handoff resumes at the same profile step.
Future<Widget> finishEinleitung(FirstRunCoordinator coordinator) async {
  if (AuthService.current?.isAnonymous != false) {
    await SpielprofilDraft.beginIfAbsent();
  }
  await coordinator.consumeGate();
  return afterEinleitung(firstRunCoordinator: coordinator);
}

Widget afterEinleitung({FirstRunCoordinator? firstRunCoordinator}) {
  final draft = SpielprofilDraft.read();
  if (draft == null || draft.step == SpielprofilStep.complete) {
    return AppShell(firstRunCoordinator: firstRunCoordinator);
  }
  return Builder(
    builder: (context) => SpielprofilScreen(
      initial: draft,
      onFinished: () {
        AppShell.openStageTab(SoriStageTab.learn.index);
        Navigator.of(context).pushAndRemoveUntil(
          SoriTransitions.firstRun(
            context,
            (_) => AppShell(firstRunCoordinator: firstRunCoordinator),
          ),
          (_) => false,
        );
      },
    ),
  );
}
