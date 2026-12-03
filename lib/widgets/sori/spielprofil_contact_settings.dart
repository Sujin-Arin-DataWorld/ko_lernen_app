import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
// The app supports Flutter 3.47, before the standalone material_ui migration.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/spielprofil_contacts.dart';
import 'age_gate_prompt.dart';

class SpielprofilContactSettings extends StatelessWidget {
  const SpielprofilContactSettings({
    super.key,
    this.unavailable = const SizedBox.shrink(),
  });

  final Widget unavailable;

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty || !SpielprofilContacts.supported) {
      return unavailable;
    }
    final auth = FirebaseAuth.instance;
    return StreamBuilder<User?>(
      stream: auth.userChanges(),
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null || user.isAnonymous || user.phoneNumber == null) {
          return unavailable;
        }
        return _Settings(
          key: ValueKey((user.uid, user.phoneNumber)),
          uid: user.uid,
        );
      },
    );
  }
}

class _Settings extends StatefulWidget {
  const _Settings({super.key, required this.uid});
  final String uid;
  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  final _contacts = SpielprofilContacts();
  bool? _enabled;
  bool _busy = false;
  bool _failed = false;
  bool _scanned = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    try {
      final result = await SpielprofilContacts.visibility();
      if (mounted) {
        setState(() {
          _enabled = result;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _failed = true);
      }
    }
  }

  Future<void> _change(bool? visibility) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (visibility != false && !SpielprofilContacts.ageEligible(widget.uid)) {
        if (!await ensureOptionalCollectionAgeAllowed(context) ||
            !mounted ||
            !SpielprofilContacts.ageEligible(widget.uid)) {
          return;
        }
      }
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != widget.uid) {
        return;
      }
      if (visibility != null) {
        await SpielprofilContacts.setVisibility(visibility);
        if (mounted) {
          setState(() => _enabled = visibility);
        }
      } else {
        if (!await _contacts.requestSync()) {
          return;
        }
        await _contacts.finish();
        if (mounted) {
          setState(() => _scanned = true);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final matches = SpielprofilContacts.matchedNames;
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.manage_search),
          title: Text(t.spielprofilAllowLookup),
          subtitle: Text(t.spielprofilLookupDescription),
          value: _enabled ?? false,
          onChanged: _enabled == null || _busy ? null : _change,
        ),
        ListTile(
          leading: const Icon(Icons.contacts_outlined),
          title: Text(t.spielprofilContacts),
          subtitle: matches.isEmpty
              ? (_scanned ? Text(t.spielprofilNoContactMatches) : null)
              : Text(
                  matches.join(', '),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
          onTap: _busy ? null : () => _change(null),
        ),
        if (_failed)
          ListTile(
            title: Text(t.spielprofilContactsUnavailable),
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: t.spielprofilRetryContacts,
              onPressed: _busy ? null : _read,
            ),
          ),
      ],
    );
  }
}
