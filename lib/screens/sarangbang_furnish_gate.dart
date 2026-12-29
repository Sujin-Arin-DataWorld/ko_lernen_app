import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/hanok_estate.dart';
import '../models/yeopjeon_wallet.dart';
import '../services/yeopjeon_service.dart';
import '../widgets/app_loading.dart';
import '../widgets/sori/app_bar.dart';
import '../widgets/sori/empty_state.dart';

/// Opens the furnishing screen once the Sarangchae stands.
///
/// Every entry (study room, bojagi, reward ledger) goes through the one route
/// that builds this gate. Items won earlier stay in the collection.
class SarangbangFurnishGate extends StatefulWidget {
  const SarangbangFurnishGate({
    super.key,
    required this.child,
    this.loadWallet,
  });

  final Widget child;
  final Future<YeopjeonWallet> Function()? loadWallet;

  @override
  State<SarangbangFurnishGate> createState() => _SarangbangFurnishGateState();
}

class _SarangbangFurnishGateState extends State<SarangbangFurnishGate> {
  late Future<YeopjeonWallet> _wallet = _load();

  Future<YeopjeonWallet> _load() =>
      (widget.loadWallet ?? YeopjeonService.loadCurrent)();

  void _retry() {
    final next = _load();
    setState(() {
      _wallet = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<YeopjeonWallet>(
      future: _wallet,
      builder: (context, snapshot) {
        final wallet = snapshot.data;
        if (wallet != null && HanokEstate.roomsOpen(wallet.seasonOwnedStage)) {
          return widget.child;
        }
        final t = AppL10n.of(context);
        final waiting = snapshot.connectionState != ConnectionState.done;
        return Scaffold(
          appBar: SoriAppBar(
            title: t.sarangbangFurnishTitle,
            textScale: MediaQuery.textScalerOf(context).scale(1),
            viewportWidth: MediaQuery.sizeOf(context).width,
          ),
          body: SafeArea(
            child: Center(
              child: waiting
                  ? const AppLoading()
                  : SingleChildScrollView(
                      child: snapshot.hasError
                          ? SoriEmptyState(
                              icon: Icons.refresh_rounded,
                              title: t.sarangbangFurnishTitle,
                              ctaLabel: t.btnRetry,
                              onCta: _retry,
                            )
                          : SoriEmptyState(
                              icon: Icons.chair_outlined,
                              title: t.sarangbangFurnishLockedTitle,
                              body: t.sarangbangFurnishLockedBody,
                            ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
