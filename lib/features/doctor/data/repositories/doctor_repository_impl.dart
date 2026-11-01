import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repositories/doctor_repository.dart';
import '../datasources/doctor_remote_datasource.dart';
import '../doctor_models.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  final DoctorRemoteDataSource _remoteDataSource;

  DoctorRepositoryImpl(this._remoteDataSource);

  @override
  Future<Result<DoctorProfile>> getDoctorDetails(String doctorId, {String? token}) async {
    try {
      final response = await _remoteDataSource.getDoctorProfile(doctorId, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to load doctor profile',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }

      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      final profile = DoctorProfile.fromJson(data);
      return Success(profile);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<List<DoctorProfile>>> getDoctors({String? specialty, String? token}) async {
    try {
      final list = await _remoteDataSource.getDoctors(specialty: specialty, token: token);
      final profiles = list
          .whereType<Map<String, dynamic>>()
          .map((json) => DoctorProfile.fromJson(json))
          .toList();
      return Success(profiles);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<DoctorProfile>> updateDoctorProfile(
    String doctorId,
    Map<String, dynamic> data, {
    String? token,
    String? imagePath,
  }) async {
    try {
      final response = await _remoteDataSource.updateDoctorProfile(
        doctorId,
        data,
        token: token,
        imagePath: imagePath,
      );

      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to update doctor profile',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }

      final resData = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;

      final profile = DoctorProfile.fromJson(resData);
      return Success(profile);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> getSpecialties({String? token}) async {
    try {
      final list = await _remoteDataSource.getMedicalSpecialties(token: token);
      final result = list.whereType<Map<String, dynamic>>().toList();
      return Success(result);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<DoctorEducation>> addEducation(
    Map<String, dynamic> data, {
    String? token,
  }) async {
    try {
      final response = await _remoteDataSource.addDoctorEducation(data, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to add education',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final resData = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final education = DoctorEducation.fromJson(resData);
      return Success(education);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<dynamic>> updateEducation(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    try {
      final response =
          await _remoteDataSource.updateDoctorEducation(id, data, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to update education',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      return Success(response['data']);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<bool>> deleteEducation(
    dynamic id, {
    String? token,
  }) async {
    try {
      final response = await _remoteDataSource.deleteDoctorEducation(id, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to delete education',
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
  Future<Result<DoctorExperience>> addExperience(
    Map<String, dynamic> data, {
    String? token,
  }) async {
    try {
      final response = await _remoteDataSource.addDoctorExperience(data, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to add experience',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      final resData = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final experience = DoctorExperience.fromJson(resData);
      return Success(experience);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<dynamic>> updateExperience(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    try {
      final response =
          await _remoteDataSource.updateDoctorExperience(id, data, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to update experience',
          statusCode: response['code'] is int ? response['code'] as int : 400,
        );
      }
      return Success(response['data']);
    } on AppException catch (e) {
      return Error(e.message, statusCode: e.statusCode ?? 400);
    } catch (e) {
      return Error(e.toString());
    }
  }

  @override
  Future<Result<bool>> deleteExperience(
    dynamic id, {
    String? token,
  }) async {
    try {
      final response = await _remoteDataSource.deleteDoctorExperience(id, token: token);
      if (response['success'] == false) {
        return Error(
          response['message']?.toString() ?? 'Failed to delete experience',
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
}
