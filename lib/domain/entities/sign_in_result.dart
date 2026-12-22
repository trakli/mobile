import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trakli/domain/entities/user_entity.dart';

part 'sign_in_result.freezed.dart';

@freezed
class SignInResult with _$SignInResult {
  const factory SignInResult.done(UserEntity user) = SignInDone;

  /// Would delete another account's unsynced changes; nothing written yet.
  const factory SignInResult.needsConfirmation({
    required UserEntity user,
    String? previousEmail,
  }) = SignInNeedsConfirmation;
}
