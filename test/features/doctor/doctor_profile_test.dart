import 'package:flutter_test/flutter_test.dart';
import 'package:medirx_patient/core/utils/result.dart';
import 'package:medirx_patient/features/doctor/data/doctor_models.dart';
import 'package:medirx_patient/features/doctor/domain/repositories/doctor_repository.dart';
import 'package:medirx_patient/features/doctor/presentation/viewmodels/doctor_profile_viewmodel.dart';

class MockDoctorRepository implements DoctorRepository {
  DoctorProfile? profileToReturn;
  String? errorToReturn;
  DoctorEducation? educationToReturn;
  DoctorExperience? experienceToReturn;

  @override
  Future<Result<DoctorProfile>> getDoctorDetails(String doctorId, {String? token}) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(profileToReturn!);
  }

  @override
  Future<Result<List<DoctorProfile>>> getDoctors({String? specialty, String? token}) async {
    return const Success([]);
  }

  @override
  Future<Result<DoctorProfile>> updateDoctorProfile(
    String doctorId,
    Map<String, dynamic> data, {
    String? token,
    String? imagePath,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(profileToReturn!);
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> getSpecialties({String? token}) async {
    return const Success([
      {
        'label': 'Medicine',
        'options': [
          {'value': 16, 'label': 'Cardiology'},
        ]
      }
    ]);
  }

  @override
  Future<Result<DoctorEducation>> addEducation(
    Map<String, dynamic> data, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(educationToReturn ?? DoctorEducation.fromJson(data));
  }

  @override
  Future<Result<dynamic>> updateEducation(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(data);
  }

  @override
  Future<Result<bool>> deleteEducation(
    dynamic id, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return const Success(true);
  }

  @override
  Future<Result<DoctorExperience>> addExperience(
    Map<String, dynamic> data, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(experienceToReturn ?? DoctorExperience.fromJson(data));
  }

  @override
  Future<Result<dynamic>> updateExperience(
    dynamic id,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return Success(data);
  }

  @override
  Future<Result<bool>> deleteExperience(
    dynamic id, {
    String? token,
  }) async {
    if (errorToReturn != null) {
      return Error(errorToReturn!);
    }
    return const Success(true);
  }
}

void main() {
  group('DoctorProfile.fromJson', () {
    test('correctly parses Doctor 38 API payload', () {
      final json38 = {
        "id": 14,
        "uuid": "5a3b09c3-ccdf-4c3c-b710-743b9048dbb6",
        "name": "Haydar Ali",
        "FirstName": "Haydar",
        "LastName": "Ali",
        "email": "haydar@gmail.com",
        "status": true,
        "mobile": "01756483925",
        "isActive": true,
        "registration_no": "AC-54254",
        "gender": null,
        "dob": null,
        "specialization": null,
        "working_institute": null,
        "designation": null,
        "qualification": null,
        "experience_years": null,
        "bio": null,
        "social": null,
        "featured": false,
        "educations": [],
        "experiences": [],
        "profile_image": null,
        "doctorreviews": [],
        "average_rating": 0,
        "review_count": 0,
        "rating_distribution": [0, 0, 0, 0, 0]
      };

      final profile = DoctorProfile.fromJson(json38);

      expect(profile.id, '14');
      expect(profile.uuid, '5a3b09c3-ccdf-4c3c-b710-743b9048dbb6');
      expect(profile.name, 'Haydar Ali');
      expect(profile.firstName, 'Haydar');
      expect(profile.lastName, 'Ali');
      expect(profile.email, 'haydar@gmail.com');
      expect(profile.phone, '01756483925');
      expect(profile.regNo, 'AC-54254');
      expect(profile.status, true);
      expect(profile.isActive, true);
      expect(profile.educations, isEmpty);
      expect(profile.experiences, isEmpty);
      expect(profile.rating, 0.0);
      expect(profile.reviewCount, 0);
    });

    test('correctly parses updated Doctor payload with all curl form fields', () {
      final jsonUpdated = {
        "id": 14,
        "uuid": "5a3b09c3-ccdf-4c3c-b710-743b9048dbb6",
        "name": "Haydar Ali",
        "FirstName": "Haydar",
        "LastName": "Ali",
        "email": "haydar@gmail.com",
        "status": true,
        "mobile": "01714774003",
        "isActive": true,
        "registration_no": "A-12345",
        "gender": "male",
        "dob": "1985-05-15",
        "specialization": "Cardiology",
        "working_institute": "Dhaka Medical College Hospital",
        "designation": "Consultant Cardiologist",
        "qualification": "MBBS, FCPS (Medicine), MD (Cardiology)",
        "experience_years": 10,
        "bio": "Experienced cardiologist specializing in cardiovascular diseases.",
        "social": {
          "facebook": "https://facebook.com/doctor",
          "linkedin": "https://linkedin.com/in/doctor",
          "twitter": "https://twitter.com/doctor"
        },
        "featured": false,
        "educations": [
          {
            "id": 24,
            "doctor_id": 14,
            "degree": "MBBS",
            "institute": "Dhaka Medical College",
            "year": "1996",
            "country": "Bangladesh"
          }
        ],
        "experiences": [],
        "profile_image": "profiles/photo.jpg",
        "doctorreviews": [],
        "average_rating": 0,
        "review_count": 0,
        "rating_distribution": [0, 0, 0, 0, 0]
      };

      final profile = DoctorProfile.fromJson(jsonUpdated);

      expect(profile.phone, '01714774003');
      expect(profile.gender, 'male');
      expect(profile.dob, '1985-05-15');
      expect(profile.specialization, 'Cardiology');
      expect(profile.hospital, 'Dhaka Medical College Hospital');
      expect(profile.designation, 'Consultant Cardiologist');
      expect(profile.qualification, 'MBBS, FCPS (Medicine), MD (Cardiology)');
      expect(profile.regNo, 'A-12345');
      expect(profile.experienceYears, 10);
      expect(profile.bio, 'Experienced cardiologist specializing in cardiovascular diseases.');
      expect(profile.social?.facebook, 'https://facebook.com/doctor');
      expect(profile.social?.linkedin, 'https://linkedin.com/in/doctor');
      expect(profile.social?.twitter, 'https://twitter.com/doctor');
      expect(profile.educations.length, 1);
      expect(profile.educations.first.id, 24);
      expect(profile.educations.first.year, '1996');
    });
  });

  group('DoctorProfileViewModel Education CRUD', () {
    test('adds education successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'Dhaka Medical College Hospital',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        educations: [
          DoctorEducation(
            id: 24,
            degree: 'MBBS',
            institute: 'Dhaka Medical College',
            year: '1985',
            country: 'Bangladesh',
          ),
        ],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.addDoctorEducation(
        doctorId: '38',
        data: {
          'doctor_id': 14,
          'degree': 'MBBS',
          'institute': 'Dhaka Medical College',
          'year': '1985',
          'country': 'Bangladesh',
        },
      );

      expect(success, true);
      expect(viewModel.isModifyingEducation, false);
      expect(viewModel.educationErrorMessage, isNull);
      expect(viewModel.doctorProfile?.educations.first.degree, 'MBBS');
    });

    test('updates education successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'Dhaka Medical College Hospital',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        educations: [
          DoctorEducation(
            id: 24,
            degree: 'MBBS',
            institute: 'Dhaka Medical College',
            year: '1996',
            country: 'Bangladesh',
          ),
        ],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.updateDoctorEducation(
        id: 24,
        doctorId: '38',
        data: {
          'doctor_id': 14,
          'degree': 'MBBS',
          'institute': 'Dhaka Medical College',
          'year': '1996',
          'country': 'Bangladesh',
        },
      );

      expect(success, true);
      expect(viewModel.isModifyingEducation, false);
      expect(viewModel.doctorProfile?.educations.first.year, '1996');
    });

    test('deletes education successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'Dhaka Medical College Hospital',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        educations: [],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.deleteDoctorEducation(
        id: 24,
        doctorId: '38',
      );

      expect(success, true);
      expect(viewModel.isModifyingEducation, false);
      expect(viewModel.doctorProfile?.educations, isEmpty);
    });
  });

  group('DoctorProfileViewModel Experience CRUD', () {
    test('adds experience successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'BRDC',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        experiences: [
          DoctorExperience(
            id: 12,
            doctorId: 14,
            hospitalName: 'BRDC',
            position: 'Consultant',
            fromYear: '1985',
            toYear: '2025',
          ),
        ],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.addDoctorExperience(
        doctorId: '38',
        data: {
          'doctor_id': 14,
          'hospital_name': 'BRDC',
          'position': 'Consultant',
          'from_year': '1985',
          'to_year': '2025',
        },
      );

      expect(success, true);
      expect(viewModel.isModifyingExperience, false);
      expect(viewModel.experienceErrorMessage, isNull);
      expect(viewModel.doctorProfile?.experiences.first.hospitalName, 'BRDC');
      expect(viewModel.doctorProfile?.experiences.first.position, 'Consultant');
    });

    test('updates experience successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'BRDC',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        experiences: [
          DoctorExperience(
            id: 12,
            doctorId: 14,
            hospitalName: 'BRDC Hospital',
            position: 'Senior Consultant',
            fromYear: '1990',
            toYear: '2025',
          ),
        ],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.updateDoctorExperience(
        id: 12,
        doctorId: '38',
        data: {
          'doctor_id': 14,
          'hospital_name': 'BRDC Hospital',
          'position': 'Senior Consultant',
          'from_year': '1990',
          'to_year': '2025',
        },
      );

      expect(success, true);
      expect(viewModel.isModifyingExperience, false);
      expect(viewModel.doctorProfile?.experiences.first.position, 'Senior Consultant');
    });

    test('deletes experience successfully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.profileToReturn = const DoctorProfile(
        id: '14',
        name: 'Haydar Ali',
        qualification: 'MBBS',
        specialization: 'Cardiology',
        regNo: 'A-12345',
        hospital: 'BRDC',
        experience: '10 Years',
        rating: 5.0,
        totalPatients: 100,
        phone: '01714774003',
        email: 'haydar@gmail.com',
        bio: 'Cardiologist',
        experiences: [],
      );

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.deleteDoctorExperience(
        id: 12,
        doctorId: '38',
      );

      expect(success, true);
      expect(viewModel.isModifyingExperience, false);
      expect(viewModel.doctorProfile?.experiences, isEmpty);
    });

    test('handles experience failure gracefully', () async {
      final mockRepo = MockDoctorRepository();
      mockRepo.errorToReturn = 'Failed to connect to experience service';

      final viewModel = DoctorProfileViewModel(mockRepo);

      final success = await viewModel.addDoctorExperience(
        doctorId: '38',
        data: {
          'doctor_id': 14,
          'hospital_name': 'BRDC',
          'position': 'Consultant',
          'from_year': '1985',
          'to_year': '2025',
        },
      );

      expect(success, false);
      expect(viewModel.isModifyingExperience, false);
      expect(viewModel.experienceErrorMessage, 'Failed to connect to experience service');
    });
  });
}
