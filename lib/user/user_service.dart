import 'package:job/constants/storage_constant.dart';
import 'package:job/utils/storage_service.dart';

saveUser(body) async {
  var obj = {
    "id": body['id'],
    "username": body['username'],
    "name": body['name'],
    "token": body['token'],
  };

  await saveJson(STORAGE_KEY_USER, obj);
}

Future<void> saveUserThumbnail(String url) async {
  var user = await loadJson(STORAGE_KEY_USER);

  user["url"] = url;

  await saveJson(STORAGE_KEY_USER, user);


  

}

getUser() async {
  var obj = await loadJson(STORAGE_KEY_USER);
  return obj;
}

Future<String?> getUserToken() async {
  var obj = await loadJson(STORAGE_KEY_USER);

  if (obj != null) {
    return obj['token'];
  } else {
    return null;
  }
}

saveUserToken(String token) async {
  await saveJson(STORAGE_KEY_USER, {"token": token});
}

deleteUser() async {
  await deleteJson(STORAGE_KEY_USER);
}

deleteUserToken() async {
  await deleteJson(STORAGE_KEY_USER);
}

Future<int> getUserId() async {
  var obj = await loadJson(STORAGE_KEY_USER);
  if (obj != null) {
    return obj['id'];
  } else {
    return 0;
  }
}

Future<String?> getUserThumbnail() async {
  var obj = await loadJson(STORAGE_KEY_USER);
  if (obj != null) {
    return obj['url'];
  } else {
    return null;
  }
}

Future<String?> getUserName() async {
  var obj = await loadJson(STORAGE_KEY_USER);
  if (obj != null) {
    return obj['username'];
  } else {
    return null;
  }
}
