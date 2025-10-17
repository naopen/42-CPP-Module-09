# C++ Module 09 - Test Scripts

このディレクトリには、C++ Module 09の全3つの課題（Exercise 00, 01, 02）を包括的にテストするスクリプトが含まれています。

## 📋 目次

- [概要](#概要)
- [テストスクリプト一覧](#テストスクリプト一覧)
- [使用方法](#使用方法)
- [各Exerciseのテスト内容](#各exerciseのテスト内容)
- [評価基準との対応](#評価基準との対応)

---

## 🎯 概要

これらのテストスクリプトは、**レビューシートの評価項目を完全に網羅**しています。
各スクリプトは以下を自動的に検証します：

- ✅ コンパイル（必須フラグ、Makefileルール）
- ✅ コンテナの使用（適切なSTLコンテナの選択）
- ✅ エラーハンドリング（不正入力、境界値）
- ✅ 機能テスト（Subject記載の全テストケース）
- ✅ アルゴリズム実装（Exercise 02のFord-Johnson）
- ✅ Orthodox Canonical Form

---

## 📁 テストスクリプト一覧

| ファイル名 | 説明 |
|-----------|------|
| `run_all_tests.sh` | **メインスクリプト** - 全Exerciseを一括実行 |
| `test_ex00.sh` | Exercise 00 (Bitcoin Exchange) のテスト |
| `test_ex01.sh` | Exercise 01 (RPN Calculator) のテスト |
| `test_ex02.sh` | Exercise 02 (PmergeMe) のテスト |
| `README.md` | このファイル（使い方ガイド） |

---

## 🚀 使用方法

### 全てのテストを実行

```bash
cd test_scripts
bash run_all_tests.sh
```

または

```bash
chmod +x run_all_tests.sh
./run_all_tests.sh
```

### 個別のExerciseをテスト

```bash
# Exercise 00のみ
./run_all_tests.sh --ex00

# Exercise 01のみ
./run_all_tests.sh --ex01

# Exercise 02のみ
./run_all_tests.sh --ex02
```

### ヘルプを表示

```bash
./run_all_tests.sh --help
```

---

## 📝 各Exerciseのテスト内容

### Exercise 00: Bitcoin Exchange

**テスト項目：**

1. **コンパイルテスト**
   - `-Wall -Wextra -Werror -std=c++98` フラグ
   - 実行ファイル `btc` の生成
   - Makefileルール（clean, fclean, re）
   - 不要なリリンク防止

2. **コンテナ使用確認**
   - `std::map` の使用（日付ベースの検索に最適）
   - コンテナ選択の妥当性

3. **エラーハンドリング**
   - 引数なし
   - 存在しないファイル
   - 空のファイル
   - 不正な日付（2001-42-42など）
   - 負の数値
   - 1000超の数値
   - フォーマットエラー
   - ※プログラムはエラーがあっても最後まで処理を続行

4. **機能テスト**
   - Subjectのinput.txt例
   - 期待される出力との照合
   - 最も近い過去の日付を使用するロジック

**実行例：**
```bash
cd test_scripts
./test_ex00.sh
```

---

### Exercise 01: RPN Calculator

**テスト項目：**

1. **コンパイルテスト**
   - `-Wall -Wextra -Werror -std=c++98` フラグ
   - 実行ファイル `RPN` の生成
   - Makefileルール

2. **コンテナ使用確認**
   - `std::stack` の使用（RPNに最適）
   - Ex00で使った`std::map`は使用していないこと

3. **エラーハンドリング**
   - 引数なし
   - 空文字列
   - 不正な演算子
   - オペランド不足
   - オペランド過剰
   - ゼロ除算
   - 括弧（サポート外）
   - 10以上の数値（Subject要件）

4. **機能テスト（Subjectの例）**
   - `8 9 * 9 - 9 - 9 - 4 - 1 +` → 42
   - `7 7 * 7 -` → 42
   - `1 2 * 2 / 2 * 2 4 - +` → 0

5. **高度なテスト（レビューシートの例）**
   - `9 8 * 4 * 4 / 2 + 9 - 8 - 8 - 1 - 6 -` → 42
   - `1 2 * 2 / 2 + 5 * 6 - 1 3 * - 4 5 * * 8 /` → 15

**実行例：**
```bash
cd test_scripts
./test_ex01.sh
```

---

### Exercise 02: PmergeMe

**テスト項目：**

1. **コンパイルテスト**
   - `-Wall -Wextra -Werror -std=c++98` フラグ
   - 実行ファイル `PmergeMe` の生成
   - Makefileルール

2. **コンテナ使用確認**
   - **2つ**の異なるコンテナを使用（必須）
   - 一般的な選択：`std::vector` と `std::deque`
   - Ex00の`std::map`、Ex01の`std::stack`は使用していないこと

3. **アルゴリズム実装確認**
   - Ford-Johnson アルゴリズム（merge-insert sort）
   - Jacobsthal数列の使用
   - バイナリ挿入
   - TAOCP Vol.3 Page 184 準拠

4. **Orthodox Canonical Form**
   - デフォルトコンストラクタ
   - コピーコンストラクタ
   - 代入演算子
   - デストラクタ

5. **エラーハンドリング**
   - 引数なし
   - 負の数値
   - 非数値入力
   - 重複値（実装による）

6. **機能テスト**
   - 小規模入力（5-10要素）
   - Subjectの例：`3 5 9 7 4` → `3 4 5 7 9`
   - エッジケース（単一要素、2要素、ソート済み、逆順）

7. **大規模入力テスト**
   - 3000要素のランダムソート
   - Linux: `shuf -i 1-100000 -n 3000`
   - macOS: `jot -r 3000 1 100000`
   - 時間計測と比較

8. **パフォーマンス分析**
   - 2つのコンテナの時間差を表示
   - 性能特性の説明

**実行例：**
```bash
cd test_scripts
./test_ex02.sh
```

---

## ✅ 評価基準との対応

### レビューシートの評価項目

このテストスクリプトは、42のレビューシートに記載されている**全ての評価項目**をカバーしています：

#### ✓ Preliminary tests
- C++98標準でのコンパイル
- 必須フラグ（-Wall -Wextra -Werror）
- Makefileの適切なルール
- 禁止関数の不使用

#### ✓ Exercise 00
- コンテナ使用（std::map推奨）
- エラーハンドリング
- 入力ファイルの処理
- 最も近い過去の日付ロジック

#### ✓ Exercise 01
- コンテナ使用（std::stack推奨、Ex00と異なる）
- RPN計算ロジック
- 全テストケースの実行

#### ✓ Exercise 02
- **2つの**コンテナ使用（Ex00, Ex01と異なる）
- Ford-Johnsonアルゴリズム実装
- Orthodox Canonical Form
- 3000要素のソート
- パフォーマンス比較

---

## 📊 出力の見方

### 成功時

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✓ ALL TESTS PASSED! Exercise XX is ready for evaluation!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 失敗時

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✗ Some tests failed. Please review the issues above.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Total Tests:  50
Passed:       45
Failed:       5
```

失敗したテストは赤色で `✗ FAILED` と表示され、詳細な情報が出力されます。

---

## 🔧 トラブルシューティング

### スクリプトが実行できない

```bash
chmod +x run_all_tests.sh
chmod +x test_ex00.sh
chmod +x test_ex01.sh
chmod +x test_ex02.sh
```

### テストデータが生成されない

Exercise 00では自動的に `test_data_ex00/` ディレクトリにテストデータが作成されます。
問題がある場合は、ディレクトリの書き込み権限を確認してください。

### コンパイルエラー

各Exerciseのディレクトリで手動コンパイルを試してください：

```bash
cd ../ex00
make fclean
make
```

---

## 📚 参考情報

### コンテナ選択の指針

| Exercise | 推奨コンテナ | 理由 |
|----------|------------|------|
| Ex00 | `std::map` | 日付をキーとした自動ソート、効率的な検索 |
| Ex01 | `std::stack` | LIFO構造がRPNに最適 |
| Ex02 | `std::vector` + `std::deque` | メモリ特性の比較に適している |

### アルゴリズムリファレンス

**Ford-Johnson Algorithm (Merge-Insert Sort)**
- TAOCP Vol.3, Page 184
- Jacobsthal数列を使用した挿入順序の最適化
- 比較回数を最小化するソートアルゴリズム

---

## 🎓 評価前チェックリスト

評価を受ける前に、以下を確認してください：

- [ ] `./run_all_tests.sh` で全テストがPASS
- [ ] 各Exerciseのディレクトリに必要なファイルが全て存在
- [ ] コードが読みやすく、適切にコメントされている
- [ ] Orthodox Canonical Formが全クラスで実装されている
- [ ] 使用したコンテナの選択理由を説明できる
- [ ] Ford-Johnsonアルゴリズムの基本原理を理解している

---

## 📞 サポート

問題が発生した場合：

1. まず個別のテストスクリプトを実行して、どのExerciseで問題が起きているか特定
2. 該当Exerciseのディレクトリで手動テストを実施
3. エラーメッセージを確認し、Subjectの要件と照らし合わせる

---

**Good luck with your evaluation! 🚀**
