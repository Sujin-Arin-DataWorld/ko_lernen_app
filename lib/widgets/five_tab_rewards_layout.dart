part of 'five_tab_artwork.dart';

/// Keeps the two reward amounts, ledger entry and word-chain reward independent
/// while the chest and parchment retain the approved aspect ratio.
class _RewardSheetLayout {
  _RewardSheetLayout(
    this.view,
    Map<String, _Layer> layers,
    Map<String, _Zone> zones,
    this.english,
  ) {
    final s = artScale;
    Rect src(String id) => artwork(layers[id]!.ink);
    final left = src('reward-row-lettering-0').left;
    final right = artLeft + 520 * s;
    final bodyBottom = view.size.height - view.railHeight;
    final windTitle = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: english ? 'Wind chime' : 'Windspiel',
        style: TextStyle(
          fontFamily: IntroFonts.serif,
          fontSize: fontSize('reward-wind-label'),
          fontWeight: FontWeight.w700,
        ),
      ),
    )..layout();
    final windWidth = math.min(
      math.max(92.0, math.max(102 * s, windTitle.width + 4)),
      (right - left) * .50,
    );
    windTitle.dispose();
    final textLeft = right - windWidth;
    final fish = src('reward-chime-fish');
    final fishDx = math.min(0.0, textLeft - 4 - fish.right);
    final chimeLeft = fish.left + fishDx;
    final bottomH = math.max(48.0, 105 * s);
    final bottom = math.min(
      bodyBottom - 16,
      view.project(const Rect.fromLTWH(0, 958, 0, 0)).top,
    );
    final bottomTop = bottom - bottomH;
    hits['knot'] = Rect.fromLTRB(left, bottomTop, chimeLeft - 8, bottom);
    hits['chime'] = Rect.fromLTRB(chimeLeft, bottomTop, right, bottom);

    final amountH = math.max(48.0, 60 * s);
    double nextTop = bottomTop;
    for (final row in [1, 0]) {
      final coinId = 'reward-coin-$row',
          amountId = row == 0 ? 'reward-plus20' : 'reward-plus10';
      final coin = src(coinId), amount = src(amountId);
      final contents = coin.expandToInclude(amount);
      final center = math.min(contents.center.dy, nextTop - 8 - amountH / 2);
      final dy = center - contents.center.dy;
      final hit = view.fitTarget(
        Rect.fromLTRB(
          contents.left - 4,
          center - amountH / 2,
          math.min(right, contents.right + 4),
          center + amountH / 2,
        ),
      );
      hits[row == 0 ? 'creditedAmount' : 'openAmount'] = hit;
      nextTop = hit.top;
      _anchors[coinId] = coin.translate(0, dy);
      _anchors[amountId] = amount.translate(0, dy);
      final titleId = 'reward-row-lettering-$row',
          statusId = 'reward-status-$row',
          markId = 'reward-mark-$row';
      final title = src(titleId);
      final statusFont = fontSize(statusId);
      final titleHeight = english
          ? fontSize(titleId) * 1.4
          : math.max(title.height, 14.0);
      final requestedTop = math.min(
        title.top,
        center - statusFont * .6 - titleHeight,
      );
      final extra = math.min(13.0, (artScale - view.scale) * 160);
      final titleTop = requestedTop + extra;
      _anchors[titleId] = Rect.fromLTWH(
        left,
        titleTop,
        english
            ? hit.left - 8 - left
            : title.width * titleHeight / title.height,
        titleHeight,
      );
      final statusY = math.max(
        titleTop + titleHeight + 2,
        math.min(src(statusId).center.dy + dy - statusFont * .58, center + 2),
      );
      final mark = src(markId);
      final markW = math.max(10.0, mark.width);
      _anchors[markId] = Rect.fromLTWH(
        left,
        statusY + (statusFont * 1.4 - markW) / 2,
        markW,
        markW,
      );
      _anchors[statusId] = Rect.fromLTRB(
        left + markW + 5,
        statusY,
        hit.left - 8,
        statusY + statusFont * 1.4,
      );
    }

    final preferredHeader = view.fitTarget(
      view.project(const Rect.fromLTRB(42, 578, 508, 670)),
    );
    final first = hits['creditedAmount']!;
    final compact = preferredHeader.bottom + 8 > first.top;
    final ledger = compact
        ? Rect.fromLTRB(
            left,
            preferredHeader.top - 6,
            first.left - 8,
            preferredHeader.bottom - 6,
          )
        : preferredHeader;
    hits['dailyQuests'] = ledger;
    final chest = view.target(zones['collection']!);
    hits['collection'] = Rect.fromLTRB(
      chest.left,
      chest.top,
      chest.right,
      math.min(chest.bottom, ledger.top - 8),
    );
    final heading = src('rewards-task-heading');
    final arrow = src('rewards-ledger-arrow');
    if (compact) {
      final arrowW = math.max(19.428, arrow.width);
      _anchors['rewards-ledger-arrow'] = Rect.fromCenter(
        center: Offset(ledger.right - arrowW / 2, ledger.center.dy - 6),
        width: arrowW,
        height: arrowW * arrow.height / arrow.width,
      );
    }
    final headerCenter = compact
        ? (ledger.left + ledger.right - math.max(19.428, arrow.width) - 4) / 2
        : heading.center.dx;
    final progressFont = fontSize('rewards-daily-count'),
        symbolFont = fontSize('rewards-daily-diamonds');
    final firstTitleTop = _anchors['reward-row-lettering-0']!.top;
    final compactHeight = math.min(
      26.0,
      math.max(22.0, firstTitleTop - sheetTop - 6),
    );
    final headingH = compact ? compactHeight : heading.height;
    final headingW = heading.width * headingH / heading.height;
    final titleY = compact ? sheetTop + 3 : heading.top;
    final progressY = compact
        ? titleY + headingH / 2 - progressFont * .70
        : src('rewards-daily-count').center.dy - progressFont * .7;
    _anchors['rewards-task-heading'] = Rect.fromLTWH(
      headerCenter - headingW / 2,
      titleY,
      headingW,
      headingH,
    );
    final totalW = symbolFont * 3.1 + 5 + progressFont * 1.85;
    // The red seal is printed into the source sheet at x=488. Keep the
    // complete counter clear of it even at the compact font floor.
    final progressRight = artLeft + 488 * s - 8;
    final progressLeft = compact
        ? progressRight - totalW
        : headerCenter - totalW / 2;
    _anchors['rewards-daily-diamonds'] = Rect.fromLTWH(
      progressLeft,
      progressY,
      symbolFont * 3.1,
      progressFont * 1.4,
    );
    _anchors['rewards-daily-count'] = Rect.fromLTWH(
      progressLeft + symbolFont * 3.1 + 5,
      progressY,
      progressFont * 1.85,
      progressFont * 1.4,
    );

    final knotBox = hits['knot']!;
    final naturalCord = src('reward-cord');
    final cordRight = math.min(naturalCord.right, knotBox.right);
    final cordLeft = math.min(left, naturalCord.left);
    final cordY = math.min(naturalCord.center.dy, bottom - 7);
    final linkScale = math.min(1.0, (cordRight - cordLeft) / naturalCord.width);
    _anchors['reward-cord'] = Rect.fromLTWH(
      cordLeft,
      cordY - naturalCord.height / 2,
      cordRight - cordLeft,
      naturalCord.height,
    );
    for (var i = 1; i <= 10; i++) {
      final id = 'reward-knot-$i', original = src(id);
      final ratio = (original.center.dx - naturalCord.left) / naturalCord.width;
      _anchors[id] = Rect.fromCenter(
        center: Offset(
          cordLeft + ratio * (cordRight - cordLeft),
          cordY + (original.center.dy - naturalCord.center.dy) * linkScale,
        ),
        width: original.width * linkScale,
        height: original.height * linkScale,
      );
    }
    final lineFont = fontSize('reward-chain-count');
    final lineY = math.min(
      src('reward-chain-count').top,
      cordY - 5 - lineFont * 1.4,
    );
    _anchors['reward-chain-count'] = Rect.fromLTWH(
      left,
      lineY,
      knotBox.width,
      lineFont * 1.4,
    );
    final chainTitle = src('reward-row-lettering-2');
    final chainTitleH = english
        ? fontSize('reward-row-lettering-2') * 1.4
        : math.max(14.0, chainTitle.height);
    _anchors['reward-row-lettering-2'] = Rect.fromLTWH(
      left,
      math.min(chainTitle.top, lineY - 2 - chainTitleH),
      english
          ? knotBox.width
          : chainTitle.width * chainTitleH / chainTitle.height,
      chainTitleH,
    );
    final windFont = fontSize('reward-wind-label'),
        captionFont = fontSize('reward-bojagi-caption');
    final windY = math.min(
      src('reward-wind-label').center.dy - windFont * .58,
      bottom - captionFont * 1.4 - 4 - windFont * 1.4,
    );
    final captionY = math.max(
      windY + windFont * 1.4 + 3,
      math.min(
        src('reward-bojagi-caption').center.dy - captionFont * .58,
        bottom - captionFont * 1.4,
      ),
    );
    _anchors['reward-wind-label'] = Rect.fromLTWH(
      textLeft,
      windY,
      windWidth,
      windFont * 1.4,
    );
    _anchors['reward-bojagi-caption'] = Rect.fromLTWH(
      textLeft,
      captionY,
      windWidth,
      captionFont * 1.4,
    );
    final bellBottom = src('reward-chime-clapper').bottom;
    final fishDy = math.min(0.0, bottom - bellBottom);
    hookOffset = Offset(fishDx, fishDy);
    for (final id in [
      'reward-chime-fish',
      'reward-chime-bell',
      'reward-chime-clapper',
    ]) {
      _anchors[id] = src(id).translate(fishDx, fishDy);
    }
    // The title and chest register independently when the paper widens.
    // Keep the entire lettering above the gold rim of the open chest.
    final oldTitle = layers['rewards-heading']!;
    final titleHit = view.target(zones['rewards']!);
    final titleHeight = oldTitle.ink.height * view.scale;
    final titleBox = Rect.fromLTWH(
      artLeft + oldTitle.ink.left * s,
      artScale > view.scale * 1.10
          ? titleHit.top - 2
          : math.max(titleHit.top - 2, titleHit.center.dy - titleHeight / 2),
      oldTitle.ink.width * titleHeight / oldTitle.ink.height,
      titleHeight,
    );
    _anchors[oldTitle.id] = titleBox;
    final naturalHit = view.fitTarget(titleBox, height: 48);
    final adjustedTitle = naturalHit.translate(
      0,
      math.max(0.0, titleHit.top - naturalHit.top),
    );
    hits['rewards'] = adjustedTitle;
    final oldChest = hits['collection']!;
    hits['collection'] = Rect.fromLTRB(
      artLeft + 12 * s,
      math.max(oldChest.top, adjustedTitle.bottom + 8),
      artLeft + 528 * s,
      oldChest.bottom,
    );
  }

  final _ArtViewport view;
  final bool english;
  Offset hookOffset = Offset.zero;
  final hits = <String, Rect>{};
  final _anchors = <String, Rect>{};

  // Use the full phone width. Very short landscape panes retain a bounded,
  // centered artboard so the learning controls and bottom rail remain usable.
  double get artScale {
    // About 516 of the master's 540 units are visible across the paper body.
    // Register the painted edges, retaining the 1:1 reference master.
    final paperFit = math.min(1.0, math.max(0.0, (view.size.width - 13) / 516));
    return math.min(
      math.max(view.size.width / 540, paperFit),
      view.scale * 1.18,
    );
  }

  bool get compactCrown => artScale > view.scale * 1.10;
  double get artLeft => (view.size.width - 540 * artScale) / 2;
  double get sheetTop =>
      view.top +
      555 * view.scale +
      math.min(8.0, (artScale - view.scale) * 100);
  double get sheetBottom => view.top + 967 * view.scale;
  Rect get chestFrame => Rect.fromLTWH(
    artLeft,
    sheetTop - 555 * artScale + (compactCrown ? 5 : 0),
    540 * artScale,
    1080 * artScale,
  );
  Rect artwork(Rect source) => Rect.fromCenter(
    center: Offset(
      artLeft + source.center.dx * artScale,
      view.top + source.center.dy * view.scale,
    ),
    width: source.width * artScale,
    height: source.height * artScale,
  );

  // Remove only blank paper between its original binding rings. The top,
  // stamp, rings, lower edge and both chest layers keep their intrinsic ratio.
  double get _trim =>
      (412 - (sheetBottom - sheetTop) / artScale).clamp(0, 83).toDouble();
  List<(double, double)> get paperCuts => [
    (631.0, 631 + _trim * .32),
    (698.0, 698 + _trim * .44),
    (908.0, 908 + _trim * .24),
  ];

  Rect paperRect(Rect source) {
    final removed = paperCuts.fold<double>(
      0,
      (n, cut) => n + (source.top - cut.$1).clamp(0, cut.$2 - cut.$1),
    );
    return Rect.fromLTWH(
      artLeft + source.left * artScale,
      sheetTop + (source.top - 555 - removed) * artScale,
      source.width * artScale,
      source.height * artScale,
    );
  }

  Widget paper(Widget image) {
    final cuts = paperCuts;
    final sections = [
      (compactCrown ? 555.0 : 0.0, cuts[0].$1),
      (cuts[0].$2, cuts[1].$1),
      (cuts[1].$2, cuts[2].$1),
      (cuts[2].$2, 971.0),
    ];
    return Positioned.fill(
      key: const ValueKey('five-tab-layer-rewards-paper-chest'),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (compactCrown)
            Positioned.fromRect(
              key: const ValueKey('five-tab-layer-rewards-upper-plate'),
              rect: chestFrame,
              child: crown(image),
            ),
          for (final (i, section) in sections.indexed)
            Positioned.fromRect(
              key: ValueKey('five-tab-layer-rewards-paper-band-$i'),
              rect: paperRect(Rect.fromLTRB(0, section.$1, 540, section.$2)),
              child: ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      top: -section.$1 * artScale,
                      width: 540 * artScale,
                      height: 1080 * artScale,
                      child: image,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget crown(Widget art) => compactCrown
      ? ClipPath(clipper: const _CompactChestOutline(), child: art)
      : art;

  double fontSize(String id) => switch (id) {
    'reward-row-lettering-0' ||
    'reward-row-lettering-1' ||
    'reward-row-lettering-2' => math.max(14.0, 22 * view.scale),
    'rewards-daily-diamonds' => math.max(12.0, 13.5 * view.scale),
    'rewards-daily-count' => math.max(12.0, 14 * view.scale),
    'reward-chain-count' => math.max(12.0, 21 * view.scale),
    'reward-wind-label' => math.max(14.0, 20 * view.scale),
    'reward-bojagi-caption' => math.max(14.0, 14.4 * view.scale),
    _ => math.max(14.0, 16 * view.scale),
  };

  Rect place(_Layer layer, Rect native) {
    if (layer.id == 'rewards-hd-chest') return chestFrame;
    final to = _anchors[layer.id];
    if (to == null) return native;
    final from = view.project(layer.ink);
    if (from.isEmpty) return native;
    final sx = to.width / from.width, sy = to.height / from.height;
    return Rect.fromLTWH(
      to.left + (native.left - from.left) * sx,
      to.top + (native.top - from.top) * sy,
      native.width * sx,
      native.height * sy,
    );
  }
}

class _CompactChestOutline extends CustomClipper<Path> {
  const _CompactChestOutline();
  @override
  Path getClip(Size size) {
    // Follow the upper wooden rim below the left heading, retaining the
    // roof on the right. Only the original blank mat below the feet is trimmed.
    final path = Path()
      ..moveTo(0, 272)
      ..cubicTo(16, 246, 28, 230, 51, 222)
      ..cubicTo(65, 212, 80, 209, 102, 209)
      ..cubicTo(150, 208, 206, 210, 239, 207)
      ..cubicTo(258, 200, 275, 200, 291, 205)
      ..cubicTo(320, 207, 343, 166, 382, 143)
      ..lineTo(540, 125)
      ..lineTo(540, 542)
      ..lineTo(0, 542)
      ..close();
    return path.transform(
      Matrix4.diagonal3Values(size.width / 540, size.height / 1080, 1).storage,
    );
  }

  @override
  bool shouldReclip(_CompactChestOutline oldClipper) => false;
}
