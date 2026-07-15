// =============================================================
// stock_screen.dart
// 在庫管理ソフト本体（画面・登録・入出庫・履歴）。
//   ・商品の一覧と、取引から計算した現在在庫を表示
//   ・入庫/出庫を記録（在庫はマイナスにしない）
//   ・商品の登録、検索、履歴の確認
// 計算は logic.dart に分けています。データはメモリ内で保持します。
// =============================================================

import 'package:flutter/material.dart';

import 'logic.dart';
import 'models.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  // メモリ内データ（サンプル付き）
  final List<Product> _products = [
    Product(id: 1, name: 'ペットボトル水'),
    Product(id: 2, name: 'ノートPC'),
  ];
  final List<Transaction> _txs = [
    Transaction(id: 1, productId: 1, type: TxType.inbound, amount: 50, note: '初期入庫'),
    Transaction(id: 2, productId: 1, type: TxType.outbound, amount: 12, note: '販売'),
    Transaction(id: 3, productId: 2, type: TxType.inbound, amount: 5),
  ];

  String _keyword = '';

  List<Product> get _visible => searchProducts(_products, _keyword);

  // 入出庫を記録する
  void _addTx(Product p, TxType type) async {
    final amount = await _askAmount(type);
    if (amount == null) return;

    // 出庫は在庫を超えないかチェック
    if (type == TxType.outbound) {
      final stock = stockOf(_txs, p.id);
      if (!canRemove(stock, amount)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('出庫できません（在庫 $stock 個）')),
        );
        return;
      }
    }
    setState(() {
      _txs.add(Transaction(
        id: nextTxId(_txs),
        productId: p.id,
        type: type,
        amount: amount,
      ));
    });
  }

  // 数量入力ダイアログ
  Future<int?> _askAmount(TxType type) async {
    final ctrl = TextEditingController();
    return showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${type.label}する数量'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(labelText: '数量', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim()) ?? 0;
              Navigator.pop(ctx, v > 0 ? v : null);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // 商品の新規登録
  void _addProduct() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('商品を登録'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: '商品名', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('登録'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() {
      _products.add(Product(id: nextProductId(_products), name: name));
    });
  }

  // 履歴の表示
  void _showHistory(Product p) {
    final history = historyOf(_txs, p.id).reversed.toList(); // 新しい順
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${p.name} の履歴'),
        content: SizedBox(
          width: 300,
          child: history.isEmpty
              ? const Text('まだ取引がありません')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final t in history)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          t.type == TxType.inbound
                              ? Icons.south_west
                              : Icons.north_east,
                          color: t.type == TxType.inbound
                              ? Colors.green
                              : Colors.red,
                        ),
                        title: Text('${t.type.label}  ${t.amount} 個'),
                        subtitle: t.note.isEmpty ? null : Text(t.note),
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('閉じる')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _visible;
    return Scaffold(
      appBar: AppBar(title: const Text('在庫管理ソフト')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '商品名で検索',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _keyword = v),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('商品がありません', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _buildRow(list[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProduct,
        tooltip: '商品を登録',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRow(Product p) {
    final stock = stockOf(_txs, p.id);
    return ListTile(
      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('在庫：$stock 個'),
      onTap: () => _showHistory(p),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 入庫
          IconButton(
            icon: const Icon(Icons.add_box, color: Colors.green),
            tooltip: '入庫',
            onPressed: () => _addTx(p, TxType.inbound),
          ),
          // 出庫
          IconButton(
            icon: const Icon(Icons.indeterminate_check_box, color: Colors.red),
            tooltip: '出庫',
            onPressed: () => _addTx(p, TxType.outbound),
          ),
          // 履歴
          IconButton(
            icon: const Icon(Icons.history, color: Colors.blueGrey),
            tooltip: '履歴',
            onPressed: () => _showHistory(p),
          ),
        ],
      ),
    );
  }
}
