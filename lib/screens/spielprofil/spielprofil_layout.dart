part of 'spielprofil_screen.dart';

typedef _Layer = Map<String, dynamic>;

class _ArtPage {
  _ArtPage(this.id, this.size, this.layers, this.hotspots, this.screenAsset);
  final String id;
  final Size size;
  final List<_Layer> layers;
  final List<_Layer> hotspots;
  final String? screenAsset;

  static Future<Map<String, _ArtPage>> load(AssetBundle bundle) async {
    final json = jsonDecode(
      await bundle.loadString('assets/spielprofil/layout.json'),
    ) as _Layer;
    final result = <String, _ArtPage>{};
    for (final value in json['screens'] as List) {
      final s = value as _Layer;
      final canvas = s['canvas'] as List;
      final id = s['id'] as String;
      result[id] = _ArtPage(
        id,
        Size((canvas[0] as num).toDouble(), (canvas[1] as num).toDouble()),
        (s['layers'] as List).cast<_Layer>(),
        (s['hotspots'] as List?)?.cast<_Layer>() ?? const [],
        s['screenAsset'] as String?,
      );
    }
    return result;
  }
}

Rect _rect(dynamic data) {
  final b = (data as List).cast<num>();
  return Rect.fromLTWH(
    b[0].toDouble(),
    b[1].toDouble(),
    b[2].toDouble(),
    b[3].toDouble(),
  );
}

const _green = Color(0xff17372c);
const _paper = Color(0xfff9e9d4);

/// Optical measurements and faces specific to the commissioned profile pages.
abstract final class _ProfileBook {
  // At this width the book's legal links and fields still have separate hits.
  static const minIllustratedWidth = 350.0;
  // Below this content width the portrait grid and country/phone row reflow.
  static const minWideControls = 300.0;
  static const primaryPlaqueWidth = 308.0;
  static const guestPlaqueWidth = 264.0;
  static const referenceWidth = 402.0;
  static const fieldRadius = 9.0;
  static const countryFieldRadius = 10.0;
  static const phoneFocusArtRadius = 22.0;
  static const codeFocusArtRadius = 19.0;
  static const inputKeyboardClearance = 84.0;
  static const heroHeight = 125.0;
  static const headingToControls = 17.0;
  static const countryDialogInset = 28.0;
  static const countryFieldWidth = 290.0;
  static const semanticsAnchor = 1.0;

  // Manifest lettering and editable text must match their painted counterparts.
  static const artSerif = 'Georgia';
  static const artSans = 'Inter';
  static const fieldFace = 'Manrope';
  static const codeFace = 'monospace';
}

extension _SpielprofilLayout on _SpielprofilScreenState {
  String _label(String id) => switch (id) {
    'mehr-entdecken' => t.spielprofilMore,
    'zur-ersten-auswahl' => t.spielprofilFirstChoice,
    'das-bin-ich' => t.spielprofilChoose,
    'anmelden' => t.spielprofilLogin,
    'weiter' => t.spielprofilNext,
    'terms' => t.spielprofilTerms,
    'privacy' => t.spielprofilPrivacy,
    'mit-google-registrieren' => t.spielprofilGoogle,
    'mit-facebook-registrieren' => t.spielprofilFacebook,
    'mit-apple-registrieren' => t.spielprofilApple,
    'als-gast-weiterlernen' => t.spielprofilGuest,
    'kontakte-synchronisieren' => t.spielprofilContacts,
    'ohne-synchronisierung-weiter' => t.spielprofilSkipContacts,
    'sms-code-anfordern' => t.spielprofilSend,
    'code-bestaetigen' => t.spielprofilVerify,
    'code-erneut-senden' => t.spielprofilResend,
    'nummer-aendern' => t.spielprofilChangeNumber,
    'country' => t.spielprofilCountry,
    'back' => MaterialLocalizations.of(context).backButtonTooltip,
    _ =>
      id.startsWith('character-')
          ? '${t.spielprofilCharacter} ${int.tryParse(id.substring(10)) ?? ""}'
          : id,
  };

  (String, String) get _heading => switch (_draft.step) {
    SpielprofilStep.select => (
      t.spielprofilTitleSelect,
      t.spielprofilBodySelect,
    ),
    SpielprofilStep.profile => (t.spielprofilTitleProfile, ''),
    SpielprofilStep.account => (
      t.spielprofilTitleAccount,
      t.spielprofilBodyAccount,
    ),
    SpielprofilStep.contacts => (
      t.spielprofilTitleContacts,
      t.spielprofilBodyContacts,
    ),
    SpielprofilStep.phone =>
      _inCode
          ? (t.spielprofilTitleCode, t.spielprofilBodyCode)
          : (t.spielprofilTitlePhone, t.spielprofilBodyPhone),
    SpielprofilStep.complete => ('', ''),
  };

  bool _enabled(String id) =>
      !_busy &&
      !_finished &&
      (id != 'code-erneut-senden' || !(_resendCooldown?.isActive ?? false));

  Widget _hit(String id, {String? label, bool? selected, Widget? visual}) {
    final enabled = _enabled(id);
    return Semantics(
      key: ValueKey('spielprofil-$id'),
      label: id == 'anmelden' && visual == null
          ? '${t.spielprofilAlready} ${label ?? _label(id)}'
          : label ?? _label(id),
      button: id != 'privacy' && id != 'terms',
      link: id == 'privacy' || id == 'terms',
      enabled: enabled,
      selected: selected,
      onTap: enabled ? () => _act(id) : null,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            canRequestFocus: enabled,
            onTap: enabled ? () => _act(id) : null,
            borderRadius: BorderRadius.circular(_ProfileBook.fieldRadius),
            focusColor: const Color(0x697fb9a0),
            child: visual ?? const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String id, {
    bool painted = false,
    double fontSize = 20,
    EdgeInsets? paintedPadding,
  }) {
    final name = id == 'name',
        age = id == 'age',
        phone = id == 'phone',
        otp = id == 'code';
    final label = name
        ? t.spielprofilName
        : age
        ? t.spielprofilAge
        : phone
        ? t.spielprofilPhone
        : t.spielprofilCode;
    final controller = name
        ? _name
        : age
        ? _age
        : phone
        ? _phone
        : _code;
    final focus = name
        ? _nameFocus
        : age
        ? _ageFocus
        : phone
        ? _phoneFocus
        : _codeFocus;
    final profileError =
        (name && _error == t.spielprofilBadName) ||
        (age && _error == t.spielprofilBadAge);
    final invalidOutline = !painted && profileError
        ? const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xff9a3426), width: 2),
          )
        : null;
    return TextField(
      key: ValueKey('spielprofil-input-$id'),
      controller: controller,
      focusNode: focus,
      enabled: !_busy,
      keyboardType: name
          ? TextInputType.name
          : phone
          ? TextInputType.phone
          : TextInputType.number,
      autofillHints: otp
          ? const [AutofillHints.oneTimeCode]
          : phone
          ? const [AutofillHints.telephoneNumberNational]
          : null,
      textInputAction: name ? TextInputAction.next : TextInputAction.done,
      onChanged: profileError
          ? (value) => _profileValueChanged(id, value)
          : null,
      inputFormatters: [
        if (age || otp) FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(
          otp
              ? 6
              : age
              ? 3
              : phone
              ? 32
              : 40,
        ),
      ],
      onSubmitted: (_) {
        if (name) {
          _ageFocus.requestFocus();
        } else if (age) {
          _editProfile();
        } else if (phone) {
          _act('sms-code-anfordern');
        } else {
          _act('code-bestaetigen');
        }
      },
      style: TextStyle(
        color: _green,
        fontSize: fontSize,
        fontFamily: painted ? _ProfileBook.fieldFace : null,
        fontWeight: painted ? FontWeight.w600 : FontWeight.w500,
      ),
      textAlignVertical: TextAlignVertical.center,
      cursorColor: _green,
      scrollPadding: const EdgeInsets.only(
        bottom: _ProfileBook.inputKeyboardClearance,
      ),
      decoration: InputDecoration(
        label: painted ? null : Text(label),
        hintText: painted
            ? null
            : (_draft.step == SpielprofilStep.select ? label : null),
        isDense: true,
        filled: !painted,
        fillColor: _paper,
        border: painted ? InputBorder.none : const OutlineInputBorder(),
        enabledBorder: painted ? InputBorder.none : invalidOutline,
        focusedBorder: painted ? InputBorder.none : invalidOutline,
        disabledBorder: painted ? InputBorder.none : null,
        contentPadding:
            paintedPadding ??
            EdgeInsets.symmetric(
              horizontal: painted ? Spacing.tight : Spacing.md,
              vertical: painted ? 0 : Spacing.md,
            ),
        suffixText: age && !painted ? t.spielprofilYears : null,
      ),
    );
  }

  Widget _namedField(
    String id,
    String label, {
    bool painted = false,
    double size = 20,
    EdgeInsets? paintedPadding,
  }) => Semantics(
    label: painted ? label : null,
    child: _field(
      id,
      painted: painted,
      fontSize: size,
      paintedPadding: paintedPadding,
    ),
  );

  Widget _layout(_ArtPage? page) {
    final normalGerman =
        Localizations.localeOf(context).languageCode == 'de' &&
        MediaQuery.textScalerOf(context).scale(16) <= 16.5;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (page == null ||
            !normalGerman ||
            constraints.maxWidth < _ProfileBook.minIllustratedWidth) {
          return _accessible(page);
        }
        final fullHeight = MediaQuery.sizeOf(context).height;
        final width = math.min(
          constraints.maxWidth,
          math.max(402.0, fullHeight * page.size.aspectRatio),
        );
        final scale = width / page.size.width;
        final height = page.size.height * scale;
        final draw = <Widget>[], controls = <Widget>[];
        Widget placed(Rect r, Widget w) => Positioned(
          left: r.left * scale,
          top: r.top * scale,
          width: r.width * scale,
          height: r.height * scale,
          child: w,
        );
        Rect touchBounds(Rect box) {
          final minimum = kMinInteractiveDimension / scale;
          final width = math.max(box.width, minimum);
          final height = math.max(box.height, minimum);
          return Rect.fromLTWH(
            (box.center.dx - width / 2)
                .clamp(0, page.size.width - width)
                .toDouble(),
            (box.center.dy - height / 2)
                .clamp(0, page.size.height - height)
                .toDouble(),
            width,
            height,
          );
        }

        if (page.screenAsset != null) {
          draw.add(
            Positioned.fill(
              child: Image.asset(
                page.screenAsset!,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
          );
        }
        for (final layer in page.layers) {
          final id = layer['id'] as String;
          final type = layer['type'] as String;
          final bounds = layer['bounds'];
          if (bounds == null) continue;
          final box = _rect(bounds);
          final asset = layer['asset'] as String?;
          final visual = layer['visualAsset'] as String?;
          if (type != 'editableText' &&
              visual != null &&
              page.screenAsset == null) {
            draw.add(
              placed(
                _rect(layer['visualBounds'] ?? bounds),
                Image.asset(
                  visual,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            );
          }
          if (asset != null && page.screenAsset == null) {
            draw.add(
              placed(
                box,
                Image.asset(
                  asset,
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            );
          }
          if (type == 'action' || type == 'plaque') {
            final factor = _ProfileBook.referenceWidth / page.size.width;
            draw.add(
              placed(
                box,
                ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: SizedBox(
                      width: box.width * factor,
                      height: box.height * factor,
                      child: _plaque(id),
                    ),
                  ),
                ),
              ),
            );
          }
          final hit = _rect(layer['hitBounds'] ?? bounds);
          switch (type) {
            case 'action':
              final action = layer['action'] as String? ?? id;
              controls.add(
                placed(
                  touchBounds(hit),
                  _hit(action, label: layer['label'] as String?),
                ),
              );
            case 'back':
              if (page.screenAsset == null && asset == null && visual == null) {
                final path = layer['path'] as List?;
                final original = path
                    ?.map(
                      (e) => Offset(
                        (e[0] as num).toDouble() - box.left,
                        (e[1] as num).toDouble() - box.top,
                      ),
                    )
                    .toList();
                if (original != null) {
                  draw.add(
                    placed(
                      box,
                      CustomPaint(
                        painter: _BackPainter(
                          original,
                          scale,
                          (layer['strokeWidth'] as num?)?.toDouble() ?? 7,
                        ),
                      ),
                    ),
                  );
                }
              }
              controls.add(placed(touchBounds(hit), _hit('back')));
            case 'text':
              final value = layer['content'] as String? ?? '';
              if (value.isEmpty) continue;
              final lines = layer['lineData'] as List?;
              if (asset == null && visual == null && page.screenAsset == null) {
                final bold = layer['fontStyle'] == 'Bold';
                final style = TextStyle(
                  color: _color(layer['color']),
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  fontFamily: layer['fontFamily'] == _ProfileBook.artSerif
                      ? _ProfileBook.artSerif
                      : _ProfileBook.artSans,
                  fontFamilyFallback:
                      layer['fontFamily'] == _ProfileBook.artSerif
                      ? ['serif', SoriLocaleFonts.german.heading]
                      : const [_ProfileBook.fieldFace, 'sans-serif'],
                  fontSize:
                      ((layer['fontSize'] as num?)?.toDouble() ?? 34) * scale,
                  height: 1,
                );
                if (lines != null) {
                  for (final line in lines) {
                    final ink = _rect(line['inkBounds']);
                    final align = layer['textAlign'] == 'center';
                    draw.add(
                      placed(
                        Rect.fromLTWH(
                          align ? 0 : ink.left,
                          ink.top - 5,
                          align ? page.size.width : page.size.width - ink.left,
                          ink.height + 28,
                        ),
                        ExcludeSemantics(
                          child: Text(
                            line['text'] as String,
                            style: style,
                            maxLines: 1,
                            softWrap: false,
                            textAlign: align
                                ? TextAlign.center
                                : TextAlign.start,
                          ),
                        ),
                      ),
                    );
                  }
                } else {
                  draw.add(
                    placed(
                      box,
                      ExcludeSemantics(
                        child: Text(
                          value,
                          style: style,
                          textAlign: layer['textAlign'] == 'center'
                              ? TextAlign.center
                              : TextAlign.start,
                        ),
                      ),
                    ),
                  );
                }
              }
              controls.add(
                placed(
                  box,
                  IgnorePointer(
                    child: Semantics(
                      header: id == 'title',
                      label: value,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              );
            case 'phoneInput':
              if (page.screenAsset == null && visual == null) {
                draw.add(placed(box, _inputSurface()));
              }
              draw.add(
                placed(
                  box,
                  ListenableBuilder(
                    listenable: _phoneFocus,
                    builder: (_, _) => _phoneFocus.hasFocus
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: _green, width: 2),
                              borderRadius: BorderRadius.circular(
                                _ProfileBook.phoneFocusArtRadius * scale,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              );
              final prefixBox = _rect(layer['countrySelector']);
              controls.add(
                placed(
                  touchBounds(prefixBox),
                  _hit(
                    'country',
                    label: '${t.spielprofilCountry} $_prefix',
                    visual:
                        visual != null &&
                            _prefix == (layer['defaultPrefix'] ?? '+49')
                        ? null
                        : Padding(
                            padding: EdgeInsets.all(Spacing.xs * scale),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xfffcecd5),
                                borderRadius: BorderRadius.circular(
                                  SoriRadius.tight,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _prefix,
                                        style: TextStyle(
                                          color: _green,
                                          fontSize: 33 * scale,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.expand_more,
                                    size: 31 * scale,
                                    color: _green,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              );
              controls.add(
                placed(
                  touchBounds(_rect(layer['editableBounds'])),
                  _namedField(
                    'phone',
                    t.spielprofilPhone,
                    painted: true,
                    size: 37 * scale,
                  ),
                ),
              );
            case 'otpInput':
              final cells = (layer['cellBounds'] as List).map(_rect).toList();
              for (final r in cells) {
                if (page.screenAsset == null && visual == null) {
                  draw.add(placed(r, _inputSurface()));
                }
              }
              final target = touchBounds(box);
              controls.add(placed(target, _otpBoxes(cells, target, scale)));
            case 'editableText':
              final age = id == 'age';
              final invalid =
                  _error == (age ? t.spielprofilBadAge : t.spielprofilBadName);
              draw.add(
                placed(
                  box,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        _ProfileBook.fieldRadius,
                      ),
                      border: invalid
                          ? Border.all(
                              color: const Color(0xff9a3426),
                              width: 2.2,
                            )
                          : null,
                    ),
                  ),
                ),
              );
              controls.add(
                placed(
                  hit,
                  _namedField(
                    age ? 'age' : 'name',
                    age ? t.spielprofilAge : t.spielprofilName,
                    painted: true,
                    size: (layer['fontSize'] as num).toDouble() * scale,
                    paintedPadding: EdgeInsets.only(
                      left: Spacing.comfortable * scale + Spacing.tight,
                      right: age ? 145 * scale : Spacing.md,
                      top: (box.top - hit.top) * scale,
                      bottom: (hit.bottom - box.bottom) * scale,
                    ),
                  ),
                ),
              );
          }
        }
        // The first three frames already contain their German headings in
        // the approved paper artwork. Expose that copy without painting it twice.
        if (page.hotspots.isNotEmpty) {
          final (title, body) = _heading;
          controls.insert(
            0,
            Positioned(
              left: 0,
              top: 0,
              child: Semantics(
                header: true,
                label: body.isEmpty ? title : '$title. $body',
                child: const SizedBox.square(
                  dimension: _ProfileBook.semanticsAnchor,
                ),
              ),
            ),
          );
        }
        if (_draft.step == SpielprofilStep.profile) {
          controls.add(
            placed(
              const Rect.fromLTWH(124, 1254, 606, 122),
              IgnorePointer(
                child: Semantics(
                  label: _legalSentence,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          );
        }
        for (final hot in page.hotspots) {
          if (hot['action'] == 'editField') continue;
          final choosing = hot['action'] == 'chooseCharacter';
          final number = choosing ? int.parse(hot['value'].toString()) : null;
          final id = number == null ? hot['id'] as String : 'character-$number';
          var hit = _rect(hot['bounds'] ?? hot['rect']);
          if (id != 'terms' && id != 'privacy') hit = touchBounds(hit);
          controls.add(
            placed(
              hit,
              _hit(
                id,
                label: hot['accessibilityLabel'] as String?,
                selected: choosing ? number == _draft.character : null,
              ),
            ),
          );
        }
        return SingleChildScrollView(
          key: PageStorageKey(_pageId),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(children: [...draw, ...controls]),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _color(Object? hex) => hex is String && hex.startsWith('#')
      ? Color(int.tryParse('ff${hex.substring(1)}', radix: 16) ?? 0xff17372c)
      : _green;

  Widget _inputSurface() => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xfffcecd5),
      border: Border.all(color: const Color(0xff536758), width: 1.3),
      borderRadius: BorderRadius.circular(_ProfileBook.fieldRadius),
    ),
  );

  Widget _otpBoxes(List<Rect> cells, Rect box, double scale) {
    int? tappedOffset;
    return Stack(
      children: [
        Positioned.fill(
          child: ListenableBuilder(
            listenable: Listenable.merge([_codeFocus, _code]),
            builder: (context, _) {
              final value = _code.value;
              final caret = value.selection.isValid
                  ? value.selection.extentOffset
                  : value.text.length;
              final active = _codeFocus.hasFocus && value.selection.isCollapsed
                  ? caret.clamp(0, cells.length - 1)
                  : -1;
              return Stack(
                children: [
                  for (var i = 0; i < cells.length; i++)
                    Positioned(
                      left: (cells[i].left - box.left) * scale,
                      width: cells[i].width * scale,
                      top: (cells[i].top - box.top) * scale,
                      height: cells[i].height * scale,
                      child: ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              _ProfileBook.codeFocusArtRadius * scale,
                            ),
                            border: i == active
                                ? Border.all(color: _green, width: 2)
                                : null,
                            color:
                                _codeFocus.hasFocus &&
                                    value.selection.isValid &&
                                    i >= value.selection.start &&
                                    i < value.selection.end
                                ? const Color(0x44326b56)
                                : null,
                          ),
                          child: Center(
                            child: i < value.text.length
                                ? Text(
                                    value.text[i],
                                    style: TextStyle(
                                      color: _green,
                                      fontSize: 43 * scale,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : i == active
                                ? Container(color: _green, width: 2, height: 19)
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: t.spielprofilCode,
            child: Listener(
              onPointerDown: (event) {
                final x = box.left + event.localPosition.dx / scale;
                tappedOffset = cells.where((cell) => cell.center.dx < x).length;
              },
              child: TextSelectionTheme(
                data: const TextSelectionThemeData(
                  selectionColor: Colors.transparent,
                  selectionHandleColor: _green,
                ),
                child: TextField(
                  key: const ValueKey('spielprofil-input-code'),
                  controller: _code,
                  focusNode: _codeFocus,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: TextStyle(
                    color: Colors.transparent,
                    fontFamily: _ProfileBook.codeFace,
                    fontSize: 43 * scale,
                    letterSpacing: (cells[1].left - cells[0].left - 26) * scale,
                  ),
                  showCursor: false,
                  textInputAction: TextInputAction.done,
                  onTap: () {
                    final offset = tappedOffset;
                    if (offset != null) {
                      _code.selection = TextSelection.collapsed(
                        offset: math.min(offset, _code.text.length),
                      );
                      tappedOffset = null;
                    }
                  },
                  onSubmitted: (_) => _act('code-bestaetigen'),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _characterTile(_ArtPage? page, int number) {
    final key = number.toString().padLeft(2, '0');
    final asset = page?.layers
        .where((e) => e['id'] == 'tile-$key')
        .firstOrNull?['asset'];
    final choice = page?.hotspots
        .where((e) => e['id'] == 'pick-$key')
        .firstOrNull;
    final language = Localizations.localeOf(context).languageCode;
    final description =
        choice?[language == 'de'
                ? 'accessibilityLabel'
                : 'accessibilityLabelEn']
            as String?;
    final name = '${t.spielprofilCharacter} $number';
    final selected = _draft.character == number;
    final selectionArt = page?.layers
        .where((e) => e['id'] == 'selection-ring')
        .firstOrNull?['asset'];
    return AspectRatio(
      aspectRatio: 255 / 218,
      child: Tooltip(
        message: description ?? name,
        excludeFromSemantics: true,
        child: _hit(
          'character-$number',
          label: description == null ? name : '$name. $description',
          selected: selected,
          visual: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.hairline,
                  Spacing.dense,
                  Spacing.micro,
                  Spacing.hairline,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xffffebcc),
                    borderRadius: SoriRadius.brSm,
                    border: Border.all(color: const Color(0xff9d793f)),
                  ),
                  child: asset is String
                      ? Image.asset(
                          asset,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        )
                      : Center(child: Text(name)),
                ),
              ),
              if (selected && selectionArt is String)
                Image.asset(
                  selectionArt,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              if (selected && selectionArt is! String)
                const Align(
                  alignment: Alignment.topRight,
                  child: Icon(Icons.check_circle, color: _green),
                ),
            ],
          ),
        ),
      ),
    );
  }

  _ArtPage? _visiblePage(Map<String, _ArtPage>? pages) {
    final selected = pages?[_pageId];
    if (selected == null ||
        _draft.step != SpielprofilStep.select ||
        _secondRoster == (_draft.character > 6)) {
      return selected;
    }
    final sheet = pages?[_secondRoster ? 'select-07' : 'select-01'];
    if (sheet == null) return selected;
    final hero = selected.layers
        .where((l) => l['id'] == 'selected-character')
        .firstOrNull;
    return _ArtPage(
      sheet.id,
      sheet.size,
      [
        for (final layer in sheet.layers)
          if (layer['id'] != 'selection-ring')
            layer['id'] == 'selected-character' && hero != null ? hero : layer,
      ],
      sheet.hotspots,
      null,
    );
  }

  Widget _plaque(String id) => Opacity(
    opacity: _enabled(id) ? 1 : .48,
    child: SoriCtaFace(
      label: _label(id),
      metal: id == 'weiter' ? CtaMetal.gold : CtaMetal.bronze,
      compact: id == 'anmelden',
      preserveImageAspect: true,
      accessibleFontSize: id == 'anmelden' ? 20 : 22,
    ),
  );

  Widget _accessible(_ArtPage? page) {
    final (title, body) = _heading;
    final headingAlignment =
        _draft.step == SpielprofilStep.contacts ||
            _draft.step == SpielprofilStep.phone
        ? TextAlign.center
        : TextAlign.start;
    final picture = page?.layers
        .where(
          (e) =>
              ['hero', 'portrait', 'selected-character'].contains(e['id']) &&
              e['asset'] is String,
        )
        .firstOrNull;
    final labels = <String>[];
    final content = <Widget>[];
    void button(String id) {
      final layer = page?.layers
          .where((layer) => layer['id'] == id)
          .firstOrNull;
      final designWidth = layer == null || page == null
          ? (id == 'als-gast-weiterlernen'
                ? _ProfileBook.guestPlaqueWidth
                : _ProfileBook.primaryPlaqueWidth)
          : _rect(layer['bounds']).width *
                _ProfileBook.referenceWidth /
                page.size.width;
      final gap = switch (id) {
        'als-gast-weiterlernen' => Spacing.xl,
        'ohne-synchronisierung-weiter' || 'code-erneut-senden' => Spacing.lg,
        _ => Spacing.sm,
      };
      if (id == 'anmelden') {
        content.add(
          Padding(
            padding: const EdgeInsets.only(top: SoriGaps.cardGap),
            child: Text(t.spielprofilAlready, textAlign: TextAlign.center),
          ),
        );
      }
      content.add(
        Padding(
          padding: EdgeInsets.only(top: gap),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    designWidth *
                    MediaQuery.textScalerOf(context).scale(16) /
                    16,
                minHeight: kMinInteractiveDimension,
              ),
              child: _hit(id, visual: _plaque(id)),
            ),
          ),
        ),
      );
    }

    switch (_draft.step) {
      case SpielprofilStep.select:
        final start = _secondRoster ? 7 : 1;
        content.add(
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = Spacing.sm;
              final columns =
                  constraints.maxWidth < _ProfileBook.minWideControls ||
                      MediaQuery.textScalerOf(context).scale(16) >= 24
                  ? 2
                  : 3;
              final width =
                  (constraints.maxWidth - (columns - 1) * gap) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var n = start; n < start + 6; n++)
                    SizedBox(width: width, child: _characterTile(page, n)),
                ],
              );
            },
          ),
        );
        labels.addAll([
          start == 7 ? 'zur-ersten-auswahl' : 'mehr-entdecken',
          'das-bin-ich',
          'anmelden',
        ]);
      case SpielprofilStep.profile:
        content.addAll([
          _field('name'),
          const SizedBox(height: Spacing.md),
          _field('age'),
          const SizedBox(height: Spacing.control),
          _legalText(),
        ]);
        labels.add('weiter');
      case SpielprofilStep.account:
        labels.addAll([
          'mit-google-registrieren',
          'mit-facebook-registrieren',
          'mit-apple-registrieren',
          'als-gast-weiterlernen',
        ]);
      case SpielprofilStep.contacts:
        labels.addAll([
          'kontakte-synchronisieren',
          'ohne-synchronisierung-weiter',
        ]);
      case SpielprofilStep.phone:
        if (_inCode) {
          content.add(_field('code'));
          labels.addAll([
            'code-bestaetigen',
            'code-erneut-senden',
            'nummer-aendern',
          ]);
        } else {
          content.add(
            LayoutBuilder(
              builder: (context, bounds) {
                final stacked =
                    bounds.maxWidth < _ProfileBook.minWideControls ||
                    MediaQuery.textScalerOf(context).scale(16) >= 24;
                final country = Tooltip(
                  message: '${t.spielprofilCountry} $_prefix',
                  child: SoriButton.outlined(
                    key: const ValueKey('spielprofil-country'),
                    label: stacked
                        ? '${t.spielprofilCountry}  $_prefix'
                        : _prefix,
                    semanticLabel: '${t.spielprofilCountry} $_prefix',
                    trailingIcon: Icons.expand_more,
                    size: SoriButtonSize.sm,
                    accent: _green,
                    onTap: _busy ? null : () => _act('country'),
                  ),
                );
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      country,
                      const SizedBox(height: Spacing.sm),
                      _field('phone'),
                    ],
                  );
                }
                return Row(
                  children: [
                    country,
                    const SizedBox(width: Spacing.sm),
                    Expanded(child: _field('phone')),
                  ],
                );
              },
            ),
          );
          labels.add('sms-code-anfordern');
        }
      case SpielprofilStep.complete:
        break;
    }
    for (final id in labels) {
      button(id);
    }
    return ColoredBox(
      color: _paper,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.content,
          Spacing.sm,
          Spacing.content,
          Spacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                key: const ValueKey('spielprofil-back'),
                onPressed: _busy ? null : _back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back, color: _green),
              ),
            ),
            if (picture != null)
              SizedBox(
                height: _ProfileBook.heroHeight,
                child: Image.asset(
                  picture['asset'] as String,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: headingAlignment,
                style: TextStyle(
                  fontFamily: SoriLocaleFonts.german.heading,
                  fontSize: 29,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: _green,
                ),
              ),
            ),
            if (body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.tight),
                child: Text(
                  body,
                  textAlign: headingAlignment,
                  style: const TextStyle(fontSize: 16, color: _green),
                ),
              ),
            const SizedBox(height: _ProfileBook.headingToControls),
            ...content,
          ],
        ),
      ),
    );
  }

  String get _legalEnding =>
      t.spielprofilLegalEnd == '.' ? '.' : ' ${t.spielprofilLegalEnd}';

  String get _legalSentence =>
      '${t.spielprofilLegalIntro} ${t.spielprofilTerms} ${t.spielprofilLegalAnd} ${t.spielprofilPrivacy}$_legalEnding';

  Widget _legalText() {
    Widget link(String id, {String before = '', String after = ''}) =>
        Semantics(
          link: true,
          label: _label(id),
          enabled: !_busy,
          onTap: _busy ? null : () => _act(id),
          child: ExcludeSemantics(
            child: SoriTextAction(
              key: ValueKey('spielprofil-$id'),
              label: _label(id),
              onPressed: _busy ? null : () => _act(id),
              style: TextButton.styleFrom(
                foregroundColor: _green,
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.hairline,
                  vertical: Spacing.compact,
                ),
                alignment: AlignmentDirectional.centerStart,
                minimumSize: const Size(0, kMinInteractiveDimension),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (before.isNotEmpty) TextSpan(text: before),
                    TextSpan(
                      text: Localizations.localeOf(context).languageCode == 'de'
                          ? _label(id)
                                .replaceFirst(
                                  'bedingungen',
                                  '\u00adbedingungen',
                                )
                                .replaceFirst('erklärung', '\u00aderklärung')
                          : _label(id),
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (after.isNotEmpty) TextSpan(text: after),
                  ],
                ),
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: _legalSentence,
          excludeSemantics: true,
          child: Text(
            t.spielprofilLegalIntro,
            style: const TextStyle(color: _green),
          ),
        ),
        link('terms'),
        link(
          'privacy',
          before: '${t.spielprofilLegalAnd} ',
          after: _legalEnding,
        ),
      ],
    );
  }
}

class _BackPainter extends CustomPainter {
  const _BackPainter(this.points, this.scale, this.stroke);
  final List<Offset> points;
  final double scale, stroke;
  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final p = Path()..moveTo(points.first.dx * scale, points.first.dy * scale);
    for (final o in points.skip(1)) {
      p.lineTo(o.dx * scale, o.dy * scale);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * scale,
    );
  }

  @override
  bool shouldRepaint(_BackPainter old) =>
      old.scale != scale || old.stroke != stroke;
}
