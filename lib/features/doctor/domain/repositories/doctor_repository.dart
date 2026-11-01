import '../../../../core/utils/result.dart';
import '../../data/doctor_models.dart';

abstract class DoctorRepository {
  Future<Result<List<DoctorProfile>>> getDoctors({String? specialty, String? token});
  Future<Result<DoctorProfile>> getDoctorDetails(String doctorId, {String? token});
  Future<Result<DoctorProfile>> updateDoctorProfile(
    String doctorId,
    Map<String, dynamic> data, {
    String? token,
    String? imagePath,
  });
  Future<Result<List<Map<String, dynamic>>>> getSpecialties({String? token});
  Future<Result<DoctorEducation>> addEducation(
    Map<String, dynamic> data, {
    String? token,
  });
  Future<Result<dynamic>> updateEducation(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  });
  Future<Result<bool>> deleteEducation(
    dynamic id, {
    String? token,
  });
  Future<Result<DoctorExperience>> addExperience(
    Map<String, dynamic> data, {
    String? token,
  });
  Future<Result<dynamic>> updateExperience(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  });
  Future<Result<bool>> deleteExperience(
    dynamic id, {
    String? token,
  });
}
