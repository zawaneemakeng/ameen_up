/// สถานะ session ปัจจุบันของเครื่องนี้ ใช้ตอน bootstrap (splash) ตาม flowchart
enum SessionStatus {
  /// ไม่มี refresh_token ใน storage เลย -> ไป verify-identity
  noSession,

  /// มี refresh_token และ refresh สำเร็จ -> เข้า home ได้เลย
  valid,

  /// มี refresh_token แต่ถูก revoke/expired -> เคลียร์ storage แล้วไป verify-identity
  revokedOrExpired,

  /// ต่อ backend ไม่ได้ (เน็ตหลุด/timeout) -> ห้ามเคลียร์ storage เพราะ token อาจยัง valid อยู่
  networkError,

  /// server ตอบ 502/503/504 — ปิดปรับปรุง/ปลายทางล่ม ห้ามเคลียร์ storage เหมือนกัน
  maintenance,

  /// server ตอบ 500 หรือพังแบบอื่น (parse error ฯลฯ) — ห้ามเคลียร์ storage เหมือนกัน
  ///
  /// ⚠️ 3 ตัวนี้แยกกันเพื่อ "ข้อความที่บอกผู้ใช้" เท่านั้น การจัดการ session เหมือนกันหมด
  serverError,
}
