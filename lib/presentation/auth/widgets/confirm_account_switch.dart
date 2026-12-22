import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:trakli/gen/translations/locale_keys.g.dart';
import 'package:trakli/presentation/utils/dialogs.dart';
import 'package:trakli/presentation/utils/enums.dart';

/// True only if the user chooses to delete the other account's changes.
Future<bool> confirmAccountSwitch(
  BuildContext context, {
  required String newEmail,
  String? previousEmail,
}) {
  return showConfirmationDialog(
    context,
    title: LocaleKeys.signInOtherAccountTitle.tr(),
    message: previousEmail == null
        ? LocaleKeys.signInOtherAccountBodyUnknown.tr()
        : LocaleKeys.signInOtherAccountBody.tr(
            namedArgs: {
              'previousEmail': previousEmail,
              'newEmail': newEmail,
            },
          ),
    confirmText: LocaleKeys.signInOtherAccountConfirm.tr(),
    dialogType: DialogType.negative,
    buttonLayout: ButtonLayout.vertical,
  );
}
