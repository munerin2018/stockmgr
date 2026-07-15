// =============================================================
// models.dart
// 在庫管理ソフトのデータ定義。
//   ・在庫計算や検索は logic.dart
//   ・画面は stock_screen.dart
// に分けています。データはメモリ内で保持します。
//
// 特徴：在庫数は直接編集せず、「入庫/出庫の記録」から自動計算します。
// =============================================================

// 入出庫の種類
enum TxType { inbound, outbound }

extension TxTypeLabel on TxType {
  String get label => this == TxType.inbound ? '入庫' : '出庫';
}

// 商品（在庫の対象）。在庫数そのものは持たず、取引から計算する。
class Product {
  final int id;
  String name;
  Product({required this.id, required this.name});
}

// 入出庫の1件。
//   productId … どの商品か
//   type      … 入庫/出庫
//   amount    … 数量（正の数）
//   note      … メモ（任意）
class Transaction {
  final int id;
  final int productId;
  final TxType type;
  final int amount;
  final String note;

  Transaction({
    required this.id,
    required this.productId,
    required this.type,
    required this.amount,
    this.note = '',
  });
}
