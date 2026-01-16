import 'package:get/get.dart';
import 'package:mentalcare/presentation/screens/auth/controller/auth_controller.dart';

class LoginBinding extends Bindings {
  @override
    void dependencies() async{
      Get.lazyPut(()=> AuthController());
    } 
} 