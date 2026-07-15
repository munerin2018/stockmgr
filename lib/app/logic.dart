// =============================================================
// logic.dart
// 在庫管理ソフトの計算部分（純粋なロジック）。
//   ・取引履歴から在庫数を計算（入庫合計 − 出庫合計）
//   ・商品ごとの履歴の取り出し
//   ・出庫できるか（在庫を超えないか）の判定
//   ・商品の検索・ID採番
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'models.dart';

// 指定商品の在庫数を、取引履歴から計算する。
int stockOf(List<Transaction> txs, int productId) {
  int stock = 0;
  for (final t in txs) {
    if (t.productId != productId) continue;
    if (t.type == TxType.inbound) {
      stock += t.amount;
    } else {
      stock -= t.amount;
    }
  }
  return stock;
}

// 指定商品の取引履歴だけを取り出す（新しい順に並べたいときは呼び出し側で反転）。
List<Transaction> historyOf(List<Transaction> txs, int productId) {
  return txs.where((t) => t.productId == productId).toList();
}

// 出庫しても在庫がマイナスにならないか。
bool canRemove(int currentStock, int amount) {
  return amount > 0 && amount <= currentStock;
}

// 次の商品IDを採番する（最大ID+1、空なら1）。
int nextProductId(List<Product> products) {
  int maxId = 0;
  for (final p in products) {
    if (p.id > maxId) maxId = p.id;
  }
  return maxId + 1;
}

// 次の取引IDを採番する。
int nextTxId(List<Transaction> txs) {
  int maxId = 0;
  for (final t in txs) {
    if (t.id > maxId) maxId = t.id;
  }
  return maxId + 1;
}

// 商品名で絞り込む（部分一致・大文字小文字無視）。空なら全件。
List<Product> searchProducts(List<Product> products, String keyword) {
  final q = keyword.trim().toLowerCase();
  if (q.isEmpty) return List<Product>.from(products);
  return products.where((p) => p.name.toLowerCase().contains(q)).toList();
}
