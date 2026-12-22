import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/data/database/app_database.dart';
import 'package:trakli/data/repositories/auth_repository_imp.dart';
import 'package:trakli/domain/entities/config_entity.dart';

Config _config(String key, Object? value) => Config(
      clientId: 'client-$key',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      key: key,
      type: ConfigType.string,
      value: value,
    );

List<String> _keys(List<Config> configs) => configs.map((c) => c.key).toList();

void main() {
  group('partitionLoginConfigs', () {
    test('keeps a default whose target is in the list', () {
      final result = partitionLoginConfigs(
        configs: [
          _config(ConfigConstants.defaultGroup, 'group-1'),
          _config(ConfigConstants.defaultWallet, 'wallet-1'),
        ],
        groupClientIds: {'group-1'},
        walletClientIds: {'wallet-1'},
      );

      expect(_keys(result.keep), [
        ConfigConstants.defaultGroup,
        ConfigConstants.defaultWallet,
      ]);
      expect(result.stale, isEmpty);
    });

    test('marks a default stale when the list is there without it', () {
      final result = partitionLoginConfigs(
        configs: [_config(ConfigConstants.defaultGroup, 'deleted-group')],
        groupClientIds: {'group-1'},
        walletClientIds: {'wallet-1'},
      );

      expect(result.keep, isEmpty);
      expect(_keys(result.stale), [ConfigConstants.defaultGroup]);
    });

    test('keeps every default when neither list arrived', () {
      final result = partitionLoginConfigs(
        configs: [
          _config(ConfigConstants.defaultGroup, 'group-1'),
          _config(ConfigConstants.defaultWallet, 'wallet-1'),
          _config(ConfigConstants.onboardingComplete, 'true'),
        ],
        groupClientIds: const {},
        walletClientIds: const {},
      );

      expect(result.stale, isEmpty);
      expect(_keys(result.keep), [
        ConfigConstants.defaultGroup,
        ConfigConstants.defaultWallet,
        ConfigConstants.onboardingComplete,
      ]);
    });

    test('judges each default against its own list only', () {
      final result = partitionLoginConfigs(
        configs: [
          _config(ConfigConstants.defaultGroup, 'deleted-group'),
          _config(ConfigConstants.defaultWallet, 'wallet-1'),
        ],
        groupClientIds: {'group-1'},
        walletClientIds: const {},
      );

      // The group list arrived and does not hold it, so it is stale. The
      // wallet list never arrived, so its default is left alone.
      expect(_keys(result.stale), [ConfigConstants.defaultGroup]);
      expect(_keys(result.keep), [ConfigConstants.defaultWallet]);
    });

    test('keeps a default whose value is not a client id', () {
      final result = partitionLoginConfigs(
        configs: [_config(ConfigConstants.defaultGroup, 42)],
        groupClientIds: const {},
        walletClientIds: const {},
      );

      expect(result.stale, isEmpty);
      expect(_keys(result.keep), [ConfigConstants.defaultGroup]);
    });

    test('never touches a config that is not a default', () {
      final result = partitionLoginConfigs(
        configs: [
          _config(ConfigConstants.defaultCurrency, 'XAF'),
          _config(ConfigConstants.onboardingComplete, 'true'),
        ],
        groupClientIds: {'group-1'},
        walletClientIds: {'wallet-1'},
      );

      expect(result.stale, isEmpty);
      expect(result.keep, hasLength(2));
    });
  });
}
