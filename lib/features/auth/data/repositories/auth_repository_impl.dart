import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  AppUser? get currentUser => _dataSource.currentUser;

  @override
  Stream<AppUser?> watchAuthState() => _dataSource.watchAuthState();

  @override
  Future<AppUser?> signInWithEmailAndPassword(String email, String password) =>
      _dataSource.signInWithEmailAndPassword(email, password);

  @override
  Future<AppUser?> signUpWithEmailAndPassword(String email, String password, String displayName) =>
      _dataSource.signUpWithEmailAndPassword(email, password, displayName);

  @override
  Future<AppUser?> signInAnonymously() => _dataSource.signInAnonymously();

  @override
  Future<void> signOut() => _dataSource.signOut();
}

