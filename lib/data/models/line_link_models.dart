// POST /line-link/* — ผูกบัญชี LINE OA กับสมาชิก (deep link + รหัสใช้ครั้งเดียว)

/// รหัสที่เพิ่งออกให้ พร้อม URL ที่จะพาไป LINE
class LineLinkCode {
  /// รหัส 10 หลัก ให้ผู้ใช้เทียบกับที่เห็นในแชท
  final String code;

  /// ข้อความที่ LINE จะเติมไว้ในช่องพิมพ์ให้ (ผู้ใช้กดส่งเอง)
  final String messageText;

  /// เปิดแชท OA พร้อมข้อความ — ตัวหลักที่ใช้
  final String deepLink;

  /// สำรองเผื่อ deepLink เปิดไม่ขึ้น
  final String addFriendUrl;

  final DateTime expiresAt;

  const LineLinkCode({
    required this.code,
    required this.messageText,
    required this.deepLink,
    required this.addFriendUrl,
    required this.expiresAt,
  });

  factory LineLinkCode.fromJson(Map<String, dynamic> json) {
    return LineLinkCode(
      code: json['code'] as String,
      messageText: json['message_text'] as String,
      deepLink: json['deep_link'] as String,
      addFriendUrl: json['add_friend_url'] as String,
      // ⚠️ ใช้ expires_in_seconds ไม่ใช่ expires_at — นาฬิกาเครื่องผู้ใช้อาจเพี้ยน
      // แล้วรหัสจะดูหมดอายุทันทีทั้งที่ server ยังรับอยู่
      expiresAt: DateTime.now().add(
        Duration(seconds: json['expires_in_seconds'] as int),
      ),
    );
  }
}

/// สถานะการผูกปัจจุบันของสมาชิกคนนี้
class LineLinkStatus {
  /// true = ยิงแจ้งเตือนเข้า LINE ได้จริงตอนนี้
  final bool linked;

  /// pending / linked / revoked / none
  final String status;

  final DateTime? linkedAt;

  /// ขอรหัสแล้วยังไม่ได้กดส่งใน LINE
  final bool hasPendingCode;

  /// ชื่อบัญชี LINE ที่ผูกอยู่ — null ได้ถ้า server ดึงโปรไฟล์ไม่สำเร็จ
  final String? lineDisplayName;

  /// ⚠️ URL รูปของ LINE เปลี่ยนเมื่อผู้ใช้เปลี่ยนรูปโปรไฟล์ ของที่เก็บไว้จะโหลดไม่ขึ้น
  /// ฝั่ง UI ต้องมี fallback เสมอ ห้ามปล่อยเป็นช่องว่าง
  final String? linePictureUrl;

  /// เช่น U••••2192 — server ไม่เคยส่งตัวเต็มมา มีไว้ให้สมาชิกอ่านให้เจ้าหน้าที่ฟัง
  final String? lineUserIdMasked;

  /// รหัสที่ยังไม่หมดอายุตัวเต็ม (null เมื่อ hasPendingCode = false) — ออกจากหน้าผูก
  /// LINE แล้วกลับเข้ามาใหม่จะได้เห็นใบเดิมต่อ ไม่ต้องขอใหม่
  final LineLinkCode? pendingCode;

  const LineLinkStatus({
    required this.linked,
    required this.status,
    required this.linkedAt,
    required this.hasPendingCode,
    this.lineDisplayName,
    this.linePictureUrl,
    this.lineUserIdMasked,
    this.pendingCode,
  });

  factory LineLinkStatus.fromJson(Map<String, dynamic> json) {
    final rawLinkedAt = json['linked_at'] as String?;
    // server ส่งมาเฉพาะตอนมีรหัสที่ยังใช้ได้ — หน้าตาก้อนเดียวกับของ /create-code
    final rawPendingCode = json['pending_code'] as Map<String, dynamic>?;
    return LineLinkStatus(
      linked: json['linked'] as bool,
      status: json['status'] as String,
      linkedAt: rawLinkedAt == null ? null : DateTime.tryParse(rawLinkedAt),
      hasPendingCode: json['has_pending_code'] as bool,
      lineDisplayName: json['line_display_name'] as String?,
      linePictureUrl: json['line_picture_url'] as String?,
      lineUserIdMasked: json['line_user_id_masked'] as String?,
      pendingCode: rawPendingCode == null
          ? null
          : LineLinkCode.fromJson(rawPendingCode),
    );
  }
}


/// ผลของการยื่นตั๋วจากริชเมนู LINE (POST /line-link/claim) — ตั๋วมาทาง deep link
/// `ameenx://line-link?t=<ticket>` และ server เป็นคนตัดสินว่าใช้ได้ไหม แอปห้ามเดาเอง
class LineLinkClaimResult {
  final bool linked;

  /// ok / invalid / expired / used — แยกเพื่อบอกผู้ใช้ว่าต้องทำอะไรต่อ
  /// (expired กับ used = กดปุ่มในริชเมนูใหม่ ส่วน invalid = ลิงก์เพี้ยน)
  final String reason;

  /// ชื่อบัญชี LINE ที่เพิ่งผูก — มีเฉพาะตอนสำเร็จ และเป็น null ได้ถ้าดึงโปรไฟล์ไม่ขึ้น
  final String? lineDisplayName;

  /// เช่น U••••2192 — server ไม่เคยส่งตัวเต็มมาให้แอป
  final String? lineUserIdMasked;

  const LineLinkClaimResult({
    required this.linked,
    required this.reason,
    this.lineDisplayName,
    this.lineUserIdMasked,
  });

  factory LineLinkClaimResult.fromJson(Map<String, dynamic> json) {
    return LineLinkClaimResult(
      linked: json['linked'] as bool,
      reason: json['reason'] as String,
      lineDisplayName: json['line_display_name'] as String?,
      lineUserIdMasked: json['line_user_id_masked'] as String?,
    );
  }
}
