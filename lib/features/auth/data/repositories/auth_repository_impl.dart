import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<UserEntity>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        identifier: identifier,
        password: password,
      );

      // Check if backend returned success == false in 200 OK response
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Login failed',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }

      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      String? token;
      if (data['tokens'] is Map) {
        token = data['tokens']['accessToken'] ?? data['tokens']['token'];
      }
      token ??= data['accessToken'] ??
          data['token'] ??
          response['token'] ??
          data['access_token'] ??
          data['jwt'];

      if (token != null) {
        await StorageService.saveToken(token.toString());
      }

      String? refreshToken;
      if (data['tokens'] is Map) {
        refreshToken = data['tokens']['refreshToken'];
      }
      refreshToken ??= data['refreshToken'] ??
          data['refresh_token'] ??
          response['refreshToken'];

      if (refreshToken != null) {
        await StorageService.saveRefreshToken(refreshToken.toString());
      }

      // Detect role from login response
      String? detectedRole;
      final rawUser = data['user'] ?? response['user'];
      if (rawUser is Map) {
        if (rawUser['isDoctor'] == true ||
            rawUser['isPatient'] == false ||
            rawUser['registration_type'] == 'Doctor') {
          detectedRole = 'Doctor';
        } else if (rawUser['isPatient'] == true ||
            rawUser['registration_type'] == 'Patient') {
          detectedRole = 'Patient';
        } else if (rawUser['role'] != null) {
          detectedRole = rawUser['role'].toString();
        }
      }

      UserModel? userModel;
      try {
        final profileResult = await getUserProfile(
          token: token,
          fallbackRole: detectedRole,
        );
        if (profileResult.isSuccess && profileResult.data != null) {
          userModel = profileResult.data is UserModel
              ? profileResult.data as UserModel
              : UserModel.fromJson((profileResult.data as dynamic).toJson());
        }
      } catch (_) {}

      if (userModel == null) {
        final userData = rawUser ??
            (data.containsKey('email') ||
                    data.containsKey('id') ||
                    data.containsKey('name') ||
                    data.containsKey('FirstName')
                ? data
                : null);

        if (userData is Map<String, dynamic>) {
          final merged = Map<String, dynamic>.from(userData);
          if (detectedRole != null) merged['role'] = detectedRole;
          userModel = UserModel.fromJson(merged);
        } else {
          userModel = UserModel(
            id: data['id']?.toString() ?? '',
            fullName: data['name'] ?? identifier,
            email: identifier.contains('@') ? identifier : '',
            phone: !identifier.contains('@') ? identifier : null,
            role: detectedRole ?? 'Patient',
          );
        }
        await StorageService.saveUserData(userModel.toJson());
      }

      return Success(userModel);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<UserEntity>> getUserProfile({
    String? token,
    String? fallbackRole,
  }) async {
    try {
      final activeToken = token ?? await StorageService.getToken();
      final response =
          await _remoteDataSource.getUserProfile(token: activeToken);

      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to fetch user data',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }

      final profileData = response['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(response['data'] as Map<String, dynamic>)
          : Map<String, dynamic>.from(response);

      // Determine role:
      String? role = profileData['role']?.toString();
      if (role == null || role.isEmpty) {
        if (profileData['isDoctor'] == true) {
          role = 'Doctor';
        } else if (profileData['isPatient'] == false) {
          role = 'Doctor';
        } else if (profileData['isPatient'] == true) {
          role = 'Patient';
        } else if (fallbackRole != null && fallbackRole.isNotEmpty) {
          role = fallbackRole;
        } else {
          // Check local cached session
          final cached = await StorageService.getUserData();
          if (cached != null &&
              cached['role'] != null &&
              cached['role'].toString().isNotEmpty) {
            role = cached['role'].toString();
          } else if (cached != null && cached['isDoctor'] == true) {
            role = 'Doctor';
          } else {
            // Verify via patient check endpoint
            final isPatient = await _remoteDataSource.checkIsPatient();
            role = isPatient ? 'Patient' : 'Doctor';
          }
        }
      }

      profileData['role'] = role;
      final userModel = UserModel.fromJson(profileData);
      await StorageService.saveUserData(userModel.toJson());

      return Success(userModel);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<String>> refreshToken({String? token}) async {
    try {
      final activeToken = token ?? await StorageService.getToken();
      final response = await _remoteDataSource.refreshToken(token: activeToken);

      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      String? newToken;
      if (data['tokens'] is Map) {
        newToken = data['tokens']['accessToken']?.toString() ??
            data['tokens']['token']?.toString();
      }
      newToken ??= data['accessToken']?.toString() ??
          data['access_token']?.toString() ??
          data['token']?.toString() ??
          response['token']?.toString();

      if (newToken != null && newToken.isNotEmpty) {
        await StorageService.saveToken(newToken);
        return Success(newToken);
      }
      return const Error('Failed to parse refreshed token');
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<UserEntity>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String mobile,
    required String password,
    required String passwordConfirmation,
    required String registrationType,
    String? bmdcNumber,
  }) async {
    try {
      final response = await _remoteDataSource.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        mobile: mobile,
        password: password,
        passwordConfirmation: passwordConfirmation,
        registrationType: registrationType,
        bmdcNumber: bmdcNumber,
      );

      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      String? token;
      if (data['tokens'] is Map) {
        token = data['tokens']['accessToken'] ?? data['tokens']['token'];
      }
      token ??= data['accessToken'] ?? data['token'] ?? response['token'];

      if (token != null) {
        await StorageService.saveToken(token.toString());
      }

      final userData = data['user'] ?? response['user'] ?? data;
      final userModel = UserModel.fromJson(userData as Map<String, dynamic>);
      await StorageService.saveUserData(userModel.toJson());

      return Success(userModel);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<bool>> logout() async {
    try {
      final token = await StorageService.getToken();
      try {
        if (token != null && token.isNotEmpty) {
          await _remoteDataSource.logout(token: token);
        }
      } catch (_) {
        // Proceed with local logout regardless of network status
      }
      await StorageService.logout();
      return const Success(true);
    } catch (e) {
      await StorageService.logout();
      return Error(e.toString());
    }
  }

  @override
  Future<Result<String>> forgotPassword({required String email}) async {
    try {
      final response = await _remoteDataSource.forgotPassword(email: email);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to send reset link',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final message = response['message']?.toString() ??
          'We have emailed your password reset link!';
      return Success(message);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<String>> sendPasswordOtp({required String email}) async {
    try {
      final response = await _remoteDataSource.sendPasswordOtp(email: email);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to send OTP code',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final message = response['message']?.toString() ??
          'Verification code sent to your email!';
      return Success(message);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<String>> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      final response = await _remoteDataSource.verifyOtp(
        email: email,
        otpCode: otpCode,
      );
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Invalid or expired OTP code',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final message =
          response['message']?.toString() ?? 'OTP verified successfully.';
      return Success(message);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<String>> resetPassword({
    required String email,
    required String otpCode,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _remoteDataSource.resetPassword(
        email: email,
        otpCode: otpCode,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to reset password',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final message = response['message']?.toString() ??
          'Password has been reset successfully.';
      return Success(message);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<bool>> saveDeviceToken({required String token}) async {
    try {
      final response = await _remoteDataSource.saveDeviceToken(token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to save device token',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      return const Success(true);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final userData = await StorageService.getUserData();
    if (userData != null) {
      return UserModel.fromJson(userData);
    }
    return null;
  }
}
