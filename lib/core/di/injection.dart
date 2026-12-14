import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

/// เรียกใน main() ก่อน runApp() (หลัง dotenv.load) — ต้องรัน `dart run build_runner build` ก่อน build ผ่าน
@InjectableInit()
Future<void> configureDependencies() async => getIt.init();
