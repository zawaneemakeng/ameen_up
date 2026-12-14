import 'package:ameenx/core/di/injection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// สาเหตุที่คุยกับ server ไม่ได้ — แยก 3 แบบเพราะสิ่งที่ผู้ใช้ต้องทำต่อไม่เหมือนกัน
enum ConnectionErrorKind {
  /// เน็ตหลุด/timeout — ผู้ใช้เช็คอินเทอร์เน็ตเองได้
  offline,

  /// 502/503/504 — ปิดปรับปรุง/ปลายทางล่ม รอแล้วกลับมาใหม่
  maintenance,

  /// 500 หรือพังแบบอื่น — ไม่เกี่ยวกับเน็ตผู้ใช้ ไม่หายต้องแจ้งสหกรณ์
  serverError,
}

/// แยก "เน็ตผู้ใช้หลุด" ออกจาก "server ล่ม" สำหรับ error ที่ต่อไม่ติดตั้งแต่แรก
///
/// ⚠️ DioException แยกสองเคสนี้ไม่ออก — เน็ตหลุดกับ server ดับทั้งเครื่อง (ไม่มีแม้
/// nginx มาตอบ 502) ออกมาเป็น connectionError เหมือนกัน ต้องถาม OS เพิ่ม
///
/// ⚠️ ConnectivityResult บอกแค่ว่าเกาะ wifi/มือถืออยู่ ไม่ใช่ว่าออกเน็ตได้จริง —
/// wifi ที่ต่อติดแต่ไม่มีเน็ตจะถูกตอบเป็น maintenance
Future<ConnectionErrorKind> resolveConnectionErrorKind() async {
  try {
    final results = await getIt<Connectivity>().checkConnectivity();
    final hasNetwork = results.any((r) => r != ConnectivityResult.none);
    return hasNetwork
        ? ConnectionErrorKind.maintenance
        : ConnectionErrorKind.offline;
  } catch (_) {
    return ConnectionErrorKind.offline; // ถาม OS ไม่ได้ -> ใช้ข้อความเดิม
  }
}
