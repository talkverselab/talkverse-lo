// 안드로이드 구독 바꾸기 — 월 → 연으로 살 때 지금 가진 구독을 넘겨 두 번 결제되지 않게 한다(2026-12-25).
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:lao_universe/data/purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

GooglePlayPurchaseDetails gp(String id, PurchaseStatus st, {int time = 0}) => GooglePlayPurchaseDetails(
      productID: id,
      verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: 'token-$id', source: 'google_play'),
      transactionDate: '$time',
      status: st,
      billingClientPurchase: PurchaseWrapper(
          orderId: id, packageName: 'x', purchaseTime: time, purchaseToken: 'token-$id', signature: '', products: [id], isAutoRenewing: true, originalJson: '{}', isAcknowledged: true, purchaseState: PurchaseStateWrapper.purchased),
    );

void main() {
  setUp(() {
    Purchase.lang = 'lo';
    Purchase.plans = const [Plan('lang_lo_1m', 1, 0), Plan('lang_lo_3m', 3, 0), Plan('lang_lo_1y', 12, 0), Plan('lang_lo_life', 0, 0), Plan('all_1y', 12, 0, bundle: true)];
  });

  test('사기 직전에 Play 가 돌려준 구독 가운데 이 언어의 다른 구독을 넘긴다', () {
    final old = DateTime(2025, 1, 1).millisecondsSinceEpoch; // 여러 번 갱신된 구독 — 구매 시각은 처음 그대로
    final m1 = gp('lang_lo_1m', PurchaseStatus.purchased, time: old), m3 = gp('lang_lo_3m', PurchaseStatus.purchased, time: old + 1);
    final all = gp('all_1y', PurchaseStatus.purchased, time: old + 9), life = gp('lang_lo_life', PurchaseStatus.purchased, time: old + 9), th = gp('lang_th_1m', PurchaseStatus.purchased, time: old + 9);
    expect(Purchase.subToReplace('lang_lo_1y', []), isNull); // 처음 사는 사람
    expect(Purchase.subToReplace('lang_lo_1y', [all, life, th]), isNull); // 이 언어의 구독이 아니다
    expect(Purchase.subToReplace('lang_lo_1y', [all, m1])!.productID, 'lang_lo_1m');
    expect(Purchase.subToReplace('lang_lo_1y', [m1, m3])!.productID, 'lang_lo_3m'); // 나중에 산 것
    expect(Purchase.subToReplace('lang_lo_1m', [m1]), isNull); // 같은 상품
    expect([Purchase.subToReplace('lang_lo_life', [m1]), Purchase.subToReplace('all_1y', [m1])], [null, null]);
  });

  test('자동 갱신 중인 구독은 처음 산 날이 오래됐어도 열려 있다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    Purchase.ownStream = false;
    Purchase.owned.value = const {};
    // 영수증 칸은 기기(iOS·안드로이드)에서만 채워진다 — 여기서는 권한만 본다
    await Purchase.onPurchaseUpdates([gp('lang_lo_1m', PurchaseStatus.restored, time: DateTime(2026, 1, 1).millisecondsSinceEpoch)]);
    expect(Purchase.owns('lo'), isTrue);
    Purchase.ownStream = true;
    Purchase.owned.value = const {};
  });
}
