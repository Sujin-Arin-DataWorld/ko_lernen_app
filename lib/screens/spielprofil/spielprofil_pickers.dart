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
      constraints: BoxConstraints(maxWidth: 480),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0xff9b865e)),
      ),
    ),
    builder: (context) {
      final enlarged = MediaQuery.textScalerOf(context).scale(16) > 16.5;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: enlarged ? double.infinity : 308,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          t.spielprofilLogin,
                          style: const TextStyle(
                            color: _green,
                            fontFamily: 'Belgrano',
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
                        width: 48,
                        height: 48,
                      ),
                      color: _green,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              for (final (provider, label) in providers) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: enlarged ? double.infinity : 308,
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: TextButton(
                    key: ValueKey('spielprofil-login-$provider'),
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
    borderRadius: BorderRadius.circular(10),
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        title: Text(
          t.spielprofilCountry,
          style: const TextStyle(color: _green, fontFamily: 'Belgrano'),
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
              width: 290,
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
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: _green,
              minimumSize: const Size(64, 48),
            ),
            onPressed: () => Navigator.pop(context),
            child: Text(t.btnCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: const Color(0xfffff5e8),
              minimumSize: const Size(80, 48),
            ),
            onPressed: submit,
            child: Text(t.spielprofilNext),
          ),
        ],
      );
    },
  );
}
