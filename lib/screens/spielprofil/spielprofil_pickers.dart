part of 'spielprofil_screen.dart';

Future<String?> _showSpielprofilLogin(BuildContext context) {
  final t = AppL10n.of(context);
  final providers = [
    ('google', t.spielprofilLoginGoogle),
    ('facebook', t.spielprofilLoginFacebook),
    ('apple', t.spielprofilLoginApple),
  ];
  final labels = [for (final provider in providers) provider.$2];
  return showSoriSheet<String>(
    context: context,
    presentation: const SoriSheetPresentation(
      backgroundColor: _paper,
      constraints: BoxConstraints(maxWidth: SoriBreakpoints.content),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SoriRadius.xl),
        ),
        side: BorderSide(color: Color(0xff9b865e)),
      ),
    ),
    builder: (context) {
      final enlarged = MediaQuery.textScalerOf(context).scale(16) > 16.5;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.content,
            Spacing.md,
            Spacing.content,
            Spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: enlarged
                      ? double.infinity
                      : _ProfileBook.primaryPlaqueWidth,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          t.spielprofilLogin,
                          style: TextStyle(
                            color: _green,
                            fontFamily: SoriLocaleFonts.german.heading,
                            fontSize: 24,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('spielprofil-login-close'),
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      constraints: const BoxConstraints.tightFor(
                        width: kMinInteractiveDimension,
                        height: kMinInteractiveDimension,
                      ),
                      color: _green,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              for (final (provider, label) in providers) ...[
                const SizedBox(height: Spacing.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: enlarged
                        ? double.infinity
                        : _ProfileBook.primaryPlaqueWidth,
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: SoriTextAction(
                    key: ValueKey('spielprofil-login-$provider'),
                    label: label,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: _green,
                    ),
                    onPressed: () => Navigator.pop(context, provider),
                    child: SoriCtaFace(
                      label: label,
                      preserveImageAspect: true,
                      accessibleFontSize: 22,
                      stableLabels: labels,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

Future<String?> _showSpielprofilCountry(BuildContext context, String prefix) {
  final t = AppL10n.of(context);
  final form = GlobalKey<FormState>();
  var input = prefix;
  final valid = RegExp(r'^\+?[1-9]\d{0,2}$');
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(_ProfileBook.countryFieldRadius),
    borderSide: const BorderSide(color: Color(0xff647667)),
  );
  return showSoriDialog<String>(
    context: context,
    builder: (context) {
      void submit() {
        if (form.currentState!.validate()) {
          Navigator.pop(context, '+${input.trim().replaceFirst('+', '')}');
        }
      }

      return SoriDialog(
        backgroundColor: _paper,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: _ProfileBook.countryDialogInset,
          vertical: Spacing.xl,
        ),
        title: Text(
          t.spielprofilCountry,
          style: TextStyle(
            color: _green,
            fontFamily: SoriLocaleFonts.german.heading,
          ),
        ),
        content: Form(
          key: form,
          child: TextSelectionTheme(
            data: const TextSelectionThemeData(
              cursorColor: _green,
              selectionColor: Color(0x44326b56),
              selectionHandleColor: _green,
            ),
            child: SizedBox(
              width: _ProfileBook.countryFieldWidth,
              child: Semantics(
                label: t.spielprofilCountry,
                child: TextFormField(
                  key: const ValueKey('spielprofil-input-country'),
                  initialValue: prefix,
                  autofocus: true,
                  selectAllOnFocus: true,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(color: _green, fontSize: 20),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xfffff5e8),
                    border: fieldBorder,
                    enabledBorder: fieldBorder,
                    focusedBorder: fieldBorder.copyWith(
                      borderSide: const BorderSide(color: _green, width: 2),
                    ),
                    errorMaxLines: 5,
                    errorStyle: const TextStyle(
                      color: Color(0xff812f24),
                      fontSize: 13,
                      height: 1.35,
                    ),
                    errorBorder: fieldBorder.copyWith(
                      borderSide: const BorderSide(color: Color(0xff812f24)),
                    ),
                    focusedErrorBorder: fieldBorder.copyWith(
                      borderSide: const BorderSide(
                        color: Color(0xff812f24),
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (value) => input = value,
                  validator: (value) => valid.hasMatch(value?.trim() ?? '')
                      ? null
                      : t.spielprofilBadCountry,
                  onFieldSubmitted: (_) => submit(),
                ),
              ),
            ),
          ),
        ),
        actions: [
          SoriTextAction(
            label: t.btnCancel,
            style: TextButton.styleFrom(
              foregroundColor: _green,
              minimumSize: const Size(64, 48),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 80),
            child: SoriButton.filled(
              label: t.spielprofilNext,
              onTap: submit,
              accent: _green,
              size: SoriButtonSize.sm,
            ),
          ),
        ],
      );
    },
  );
}
