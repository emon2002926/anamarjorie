import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/more_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/themes/themes.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';

/// Asks for the password before the account is deleted. Closes itself with
/// true once that is done; problems are shown inside.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.onDelete});

  /// Deletes the account, or throws.
  final Future<void> Function(String password) onDelete;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _password = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_busy) return;
    final password = _password.text;
    if (password.isEmpty) {
      setState(() => _error = MoreStrings.get('delete_enter_password'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.onDelete(password);
    } on HttpException catch (e) {
      // 400 is always the password. The server's own text starts with the name
      // of the field, which reads oddly under the only field there is.
      error = e.statusCode == 400
          ? MoreStrings.get('delete_wrong_password')
          : e.message;
    } catch (_) {
      error = CommonStrings.get('network_error');
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: warmTheme,
      child: PopScope(canPop: !_busy, child: _dialog()),
    );
  }

  Widget _dialog() {
    return AppDialog(
      title: MoreStrings.get('delete_title'),
      message: MoreStrings.get('delete_message'),
      confirmLabel: CommonStrings.get('delete'),
      cancelLabel: CommonStrings.get('cancel'),
      destructive: true,
      isBusy: _busy,
      onConfirm: _delete,
      child: TextField(
        controller: _password,
        obscureText: _hidden,
        enabled: !_busy,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _delete(),
        decoration: InputDecoration(
          hintText: MoreStrings.get('delete_password_hint'),
          errorText: _error,
          errorMaxLines: 3,
          suffixIcon: IconButton(
            icon: Icon(
              _hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppColors.warmMuted,
            ),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      ),
    );
  }
}
