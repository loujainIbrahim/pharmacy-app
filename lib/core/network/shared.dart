


import 'package:phar_app/medicine/data/medicine_model.dart';

import 'cacheHelper.dart';
List<Data>? listMedicines;
String? token;
String? fcmtoken;
String? gettoken()  {
  token =  CacheHelper.getData(key: "auth");
  print("*******the value toke is $token");
  return token;
}
void setFcmToken(String fcm){
  fcmtoken=fcm;
}
String? getFcmToken()  {
  print("*******the value toke is $fcmtoken");
  return fcmtoken;
}
List<Data>? getMedicines()  {

  return listMedicines;
}