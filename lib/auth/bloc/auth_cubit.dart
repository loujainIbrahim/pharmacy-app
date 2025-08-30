import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/cacheHelper.dart';
import '../../core/network/dioHelper.dart';
import '../../core/network/shared.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  static AuthCubit get(context) => BlocProvider.of(context);

  void pharmacistLogin({required String email, required String password}) {
    emit(LoginLoadingState());
    print('Sending login request to backend...');
   String? fcm=getFcmToken();

    print(
        'Sending data: ${jsonEncode({'email': email, 'password': password,'fcm_token':fcm})}');
    DioHelper.postData(
      url: 'auth/user/signin',
      data: {'email': email, 'password': password,'fcm_token':fcm},
    ).then((value) {
      print('Received response status:');

      print("data value is: ${value.data}");
      String $token = value.data["access_token"];
      final String role = getRoleFromToken($token);
      CacheHelper.saveData(key: "auth", value: value.data["access_token"]);
      CacheHelper.saveData(key: "role", value: role);
      token = value.data["access_token"];
      print('Role: $role');
      emit(LoginSuccessState());
      // }
    }).catchError((onError) {
      print(onError.toString());
      emit(LoginErrorState());
    });
  }
  void supplierLogin({required String email, required String password}) {
    emit(LoginLoadingState());
    print('Sending login request to backend...');
    String? fcm=getFcmToken();
    print(
        'Sending data: ${jsonEncode({'email': email, 'password': password,'fcm_token':fcm})}');

    DioHelper.postData(
      url: 'auth/supplier/signin',
      data: {'email': email, 'password': password,'fcm_token':fcm},
    ).then((value) {
      print('Received response status:');

      print("data value is: ${value.data}");
      String $token = value.data["access_token"];
      final String role = getRoleFromToken($token);
      CacheHelper.saveData(key: "auth", value: value.data["access_token"]);
      CacheHelper.saveData(key: "role", value: role);
      token = value.data["access_token"];
      print('Role: $role');
      emit(LoginSuccessState());
      // }
    }).catchError((onError) {
      print(onError.toString());
      emit(LoginErrorState());
    });
  }

  String getRoleFromToken(String token) {
    try {
      // Split the token into parts
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid token');
      }

      // Base64 decode the payload (middle part)
      final payload = parts[1];

      // Base64Url decode, with proper padding
      String normalizedPayload = base64Url.normalize(payload);
      final payloadBytes = base64Url.decode(normalizedPayload);

      // Decode JSON
      final payloadMap = json.decode(utf8.decode(payloadBytes));

      if (payloadMap is! Map<String, dynamic>) {
        throw Exception('Invalid payload');
      }

      // Return the role field
      return payloadMap['role'] ?? 'Role not found';
    } catch (e) {
      return 'Error decoding token: $e';
    }
  }

  void userRegister(
      {required String propertyName,
      required String address,
      required String contact_number,
      required String username,
      required String email,
      required String password,
      required String role}) {
    emit(RegisterLoadingState());
    String? fcm=getFcmToken();
    DioHelper.postData(
      url: 'auth/user/signup',
      data: {
        'propertyName': propertyName,
        'address': address,
        'contact_number': contact_number,
        'username': username,
        'email': email,
        'password': password,
        'role': role,
        'fcm_token':fcm
      },
    ).then((value) {
      print(value.data);


        // Handle case where value.data is not the expected structure
        emit(RegisterSuccessState(''));

    }).catchError((onError) {
      print(onError.toString());
      emit(RegisterErrorState(onError.toString()));
    });
  }
  void supplierRegister(
      {required String propertyName,
        required String warehouseAddress,
        required String contact_number,
        required String name,
        required String email,
        required String password,
        required String role,
        required String address,
        required String phone,
        required String contact_person
      }) {
    emit(RegisterLoadingState());
    String? fcm=getFcmToken();
    DioHelper.postData(
      url: 'auth/supplier/signup',
      data: {
        'propertyName': propertyName,
        'warehouseAddress': warehouseAddress,
        'contact_number': contact_number,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'address':address,
        'phone':phone,
        'contact_person':contact_person,
        'fcm_token':fcm
      },
    ).then((value) {
      print(value.data);


      // Handle case where value.data is not the expected structure
      emit(RegisterSuccessState(''));

    }).catchError((onError) {
      print(onError.toString());
      emit(RegisterErrorState(onError.toString()));
    });
  }
}
