import 'package:ameenx/core/constants/loan_type_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reccode ตรงเป๊ะ ได้รูปตาม map', () {
    expect(loanTypeAssetPathFor('ช3.'), 'assets/loan_types/car.png');
  });

  test('reccode มีช่องว่างต่อท้าย (bpchar) ยังได้รูปเดิม', () {
    expect(loanTypeAssetPathFor('ช3. '), 'assets/loan_types/car.png');
  });

  test('reccode ที่ไม่มีจุด ยังได้รูปเดิม', () {
    expect(loanTypeAssetPathFor('ช3'), 'assets/loan_types/car.png');
    expect(loanTypeAssetPathFor('ส'), 'assets/loan_types/emergency.png');
  });

  test('ไม่รู้จัก / null -> fallback', () {
    expect(loanTypeAssetPathFor(null), loanTypeFallbackAsset);
    expect(loanTypeAssetPathFor('ZZ.'), loanTypeFallbackAsset);
  });
}
