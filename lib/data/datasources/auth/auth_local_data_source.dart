import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:trakli/data/database/app_database.dart';

abstract class AuthLocalDataSource {
  Future<void> saveUser(User user);
  Future<User?> getUser(int userId);

  /// Every user row; more than one means the data's owner is unknown.
  Future<List<User>> getUsers();
  Future<void> deleteUser();
  Future<void> clearDatabase();
  Future<bool> hasUnsyncedChanges();
}

@Injectable(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase database;

  AuthLocalDataSourceImpl(this.database);

  @override
  Future<void> saveUser(User user) async {
    await database.users.insertOne(user, mode: InsertMode.insertOrReplace);
  }

  @override
  Future<User?> getUser(int userId) async {
    return (database.users.select()..where((t) => t.id.equals(userId)))
        .getSingleOrNull();
  }

  @override
  Future<List<User>> getUsers() => database.users.select().get();

  @override
  Future<void> deleteUser() async {
    await database.users.deleteAll();
  }

  @override
  Future<void> clearDatabase() async {
    await database.clearDatabase();
  }

  @override
  Future<bool> hasUnsyncedChanges() => database.hasUnsyncedChanges();
}
