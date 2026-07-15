# タスク管理：在庫管理ソフト

## 完了
- [x] データ定義（商品・取引・種類）（models.dart）
- [x] 純粋ロジック（在庫計算・履歴・出庫可否・採番・検索）（logic.dart）
- [x] 画面（一覧・入出庫・履歴・検索・登録）（stock_screen.dart）
- [x] エントリポイント（main.dart）
- [x] 自動テスト（logic_test.dart / widget_test.dart）
- [x] 起動バッチ（run.bat）
- [x] flutter analyze / test / build web 確認

## 今後の拡張候補
- [ ] ブラウザ保存（localStorage）への永続化
- [ ] 取引日時の記録と期間集計
- [ ] 在庫しきい値の警告（発注点）
- [ ] CSV入出力
- [ ] 商品の編集・削除
