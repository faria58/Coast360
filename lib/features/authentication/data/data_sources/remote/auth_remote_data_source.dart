import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/network/api_call.dart';
import '../../../../../core/network/api_config.dart';
import '../../../../../core/resources/failure.dart';
import '../../../../../core/services/push_notification_service.dart';
import '../../models/login_response_model.dart';

@lazySingleton
class AuthRemoteDataSource {
  AuthRemoteDataSource(@Named(ApiConfig.authClient) this._dio);

  final Dio _dio;

  /// `POST auth/signin` on port 800.
  ///
  /// Wrong credentials come back as HTTP 404 with an envelope reading
  /// `{"statusCode": 404, "message": "Wrong password."}`. [callApi] reads the
  /// envelope rather than the HTTP status, so that surfaces as a normal server
  /// failure carrying the server's own wording — not as a crash or a
  /// "route not found".
  Future<Either<Failure, LoginResponseModel>> login({
    required String userId,
    required String password,
  }) {
    final deviceId = PushNotificationService.installationId;
    return callApi<LoginResponseModel>(
      request: () => _dio.post<dynamic>(
        'auth/signin',
        data: {
          'userId': userId,
          'password': password,
          // Backend stores this to target the device with FCM notifications.
          // Omitted when registration has not completed yet.
          if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
        },
        options: Options(headers: const {'ClientId': ApiConfig.clientId}),
      ),
      parse: (data) =>
          LoginResponseModel.fromJson(data as Map<String, dynamic>),
    );
  }
}
