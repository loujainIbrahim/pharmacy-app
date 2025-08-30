import 'package:dio/dio.dart';
import 'package:phar_app/core/network/shared.dart';

class DioHelper {
  static late Dio dio;
  static init() {
    dio = Dio(
      BaseOptions(
          baseUrl: 'http://192.168.37.248:3333/',
          receiveDataWhenStatusError: true,
        connectTimeout: const Duration(seconds: 10),

    ));
  }

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
  }) async {
    Response response;
    dio.options.headers = {
      "Authorization": "Bearer " + "$token",
      "Accept": "application/json",
      "Content-Type": "application/json"
    };
    try {
      print('try');
      response = await dio.get(url, queryParameters: query);

    } on DioError catch (e) {
      return e.response!;
    }
    return response;
  }

  static Future<Response> postData({
    required String url,
    data,
    Map<String, dynamic>? query,
  }) async {
    print("this token in post data" );
    Response response;
    dio.options.headers = {
      "Content-Type": "application/json",
      "Accept":"application/json",
      'Authorization': "Bearer " + "$token"
    };
    print('llllllllllllllllllll');
    try {
      print('post');

      response = await dio.post(
        url,
        data: data,
        queryParameters: query,
      );
      print('ppppppppp');
    }  on DioError catch (e) {
  print(e.message);
  if (e.response != null) {
  return e.response!;
  } else {
  throw Exception("Network error: ${e.message}");
  }
  }
    return response;
  }
  static Future<Response> putData({
    required String url,
    data,
    Map<String, dynamic>? query,
  }) async {
    print("this token in post data" );
    Response response;
    dio.options.headers = {
      "Content-Type": "application/json",
      "Accept":"application/json",
      'Authorization': "Bearer " + "$token"
    };
    print('llllllllllllllllllll');
    try {
      print('post');

      response = await dio.patch(
        url,
        data: data,
        queryParameters: query,
      );
      print('ppppppppp');
    }  on DioError catch (e) {
      print(e.message);
      if (e.response != null) {
        return e.response!;
      } else {
        throw Exception("Network error: ${e.message}");
      }
    }
    return response;
  }
}
