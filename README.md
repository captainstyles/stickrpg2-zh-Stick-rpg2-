# Stick RPG 2 繁體中文化（非官方 patch-only 版）

這是給 **已購買正版 Steam 版《Stick RPG 2 Director's Cut》** 玩家使用的非官方繁體中文化工具。

本專案與 Release ZIP **不包含遊戲本體、原版 exe、完整 SWF、完整 XML 或 Adobe Flash Player 執行檔**。安裝器會使用你自己 Steam 安裝中的原版遊戲擷取工作資料，套用 `xdelta` patch，並建立一個獨立的繁中版遊戲資料夾；原版 Steam 安裝不會被覆蓋。

> 目前提供兩種版本：**v0.2.0 HD 繁中版**（可調整視窗、預設使用官方 Flash Player；附投影器品牌化選項）與 **v0.1.0 固定視窗標準繁中版**。

## 版本選擇

| 版本 | Release 資產 | 特色 |
|---|---|---|
| **v0.2.0 HD 繁中版** | `StickRPG2-ZH-HD-v0.2.0.zip` | 繁體中文 + StickRPG2-HD v1.0.3 HD 貼圖；視窗可調整大小；啟動器可選 A／B 模式（預設 B）；直接從原版遊戲套用 patch，不需要先安裝 HD mod 或漢化 patch。 |
| v0.1.0 標準繁中版 | `StickRPG2-ZH-v0.1.0.zip` | 繁體中文化，沿用原版固定視窗；不包含 HD 貼圖。 |

v0.2.0 Release ZIP 約 155 MB（Windows 顯示約 148 MiB）；v0.1.0 Release ZIP 約 21.7 MB。v0.2.0 的兩個大型 HD patch 只隨 Release ZIP 發佈，不在 git repository；下載時請確認 ZIP 完整。

## 需求

- Windows 10／11（x64）
- 已從 Steam 購買並安裝 **Stick RPG 2 Director's Cut**（Steam App ID：`307640`），版本 `1.0.0.0`
- 原版主程式 `Stick RPG 2 Director's Cut.exe` 的 SHA256 必須是：
  `2BDE20D37E45EA5AC1D517D55A89241250718F213F615982171AAD28B9B56A06`
- Steam 能正常啟動遊戲；建議先開啟 Steam 並登入
- 不需要系統管理員權限
- 安裝時會暫時啟動原版遊戲來擷取資料，安裝器會在擷取完成後自動關閉它
- v0.2.0 需要下載官方 Flash Player 32（或使用 `-FlashPlayerPath` 指定本機已有的官方檔案）

## 安裝 v0.2.0 HD 繁中版

1. 從 GitHub Releases 下載 `StickRPG2-ZH-HD-v0.2.0.zip`，**完整解壓縮**到一個資料夾；不要只複製 `.bat` 或 installer 檔。
2. 確認沒有正在執行的 Stick RPG 2。
3. 雙擊 `install_stickrpg2_zh_hd.bat`。
4. 依畫面選擇啟動器模式，或直接按 Enter 使用預設的 B 模式。
5. 安裝器會：
   - 從 Steam 的安裝資訊尋找 Stick RPG 2（找不到時會請你選取遊戲資料夾）
   - 驗證原版主程式的 SHA256
   - 取得官方 Flash Player 32.0.0.465 並驗證 SHA256；也可用 `-FlashPlayerPath` 指定
   - 用原版 exe 搭配專用 TEMP 擷取 runtime
   - 驗證五個原始目標檔的 SHA256
   - 直接套用五個原版→HD 繁中的 `xdelta` patch，並驗證五個最終 SHA256
   - 預設安裝到 `%USERPROFILE%\StickRPG2_ZH_HD`，不會寫入 Steam 資料夾
   - 建立啟動器；需要的模式檔案與桌面捷徑
6. 安裝完成後，雙擊桌面捷徑「Stick RPG 2 繁中 HD版」或資料夾中的 `Run_StickRPG2_ZH_HD.cmd` 開始玩。

安裝器預設會建立桌面捷徑；不要捷徑時可執行：

```text
install_stickrpg2_zh_hd.bat -NoShortcut
```

### 啟動器模式

- **B（預設）**：使用未修改的官方 Flash Player 32，直接以 `"Zinc Shell Mac.swf"` 啟動。視窗標題會顯示 `Adobe Flash Player 32`，可調整視窗大小；不會修改 Adobe 的檔案。
- **A**：套用 StickRPG2-HD v1.0.3 的 `projector.patch` 到官方 Flash Player，建立 `Stick RPG 2 HD.exe`，視窗標題與 icon 為 `Stick RPG 2 HD`。這是本機修改 Adobe Flash Player 的做法；Release ZIP 附有小型 `projector.patch` 與 Unlicense credit，但不包含 Adobe Flash Player。
- 安裝時如果輸入空白或使用 `-NoDialog`，一律使用 B 模式；非互動安裝 A 模式時請加 `-LauncherMode A`。
- 一次只會安裝一種啟動器模式。要切換模式，請重新執行安裝器並選擇覆蓋，或在非互動模式加上 `-Force`。

### 安裝後的資料夾

```text
%USERPROFILE%\StickRPG2_ZH_HD\
├─ Run_StickRPG2_ZH_HD.cmd
├─ flashplayer_32_sa.exe          （B 模式）或 Stick RPG 2 HD.exe（A 模式）
├─ dat.swf
├─ Minigames.swf
├─ Zinc Shell Mac.swf
├─ data\                          （srpg2_*.xml、racer-attributes.txt 等）
├─ maps\559\                      （__*.dat）
├─ tools\run_hd.ps1
├─ licenses\                      （第三方授權文件）
├─ README.txt
├─ VERSION.txt
├─ LICENSE
└─ THIRD-PARTY-NOTICES.md
```

- 安裝後的 `VERSION.txt` 會記錄 `edition=hd`、`launcher_mode=A` 或 `launcher_mode=B`。
- 原版 Steam 遊戲資料夾不會被安裝器修改，也不會被複製進安裝資料夾。
- 使用 A 模式時，安裝資料夾只會有 `Stick RPG 2 HD.exe`；使用 B 模式時，只會有 `flashplayer_32_sa.exe`。

### 進階參數（測試／除錯用）

`-GameDir "<遊戲資料夾>"`、`-InstallDir "<安裝位置>"`、`-ShortcutDir "<捷徑資料夾>"`、`-LauncherMode A|B`、`-FlashPlayerPath "<官方 flashplayer_32_sa.exe>"`、`-Force`、`-NoDialog`、`-NoShortcut`、`-KeepStaging`。

- 如果安裝資料夾位於原版 Steam 遊戲資料夾內，安裝器一律拒絕。
- 如果安裝資料夾已有本工具建立的 `VERSION.txt`（含 `edition=hd`），安裝時會提示是否覆蓋；未知的非空資料夾必須使用 `-Force`。
- `-NoDialog` 不會自動覆蓋需要確認的既有安裝；非互動覆蓋請使用 `-Force`。
- 如果下載 Flash Player 失敗，請用官方檔案搭配 `-FlashPlayerPath` 重試。

## v0.1.0 標準繁中版

v0.1.0 仍保留在 Releases。它使用固定視窗與原版遊戲 exe 的啟動方式，不包含 HD 貼圖；安裝入口是 `install_stickrpg2_zh.bat`，預設安裝到 `%USERPROFILE%\StickRPG2_ZH`。其安裝流程、資料夾與限制請參考 v0.1.0 的 Release 說明。v0.2.0 安裝器不會安裝 v0.1.0，也不會使用 v0.1.0 的 installer。

## 重要：Steam 遊戲檔案損壞／被其他 mod 改過

如果 Stick RPG 2 的 Steam 資料夾只剩 `original.exe`、缺少 `Stick RPG 2 Director's Cut.exe`，或你曾安裝過其他 mod，安裝器會拒絕繼續。這是刻意設計：`original.exe` 是其他工具留下的備份，不能當成完整安裝。

請在 Steam：

> 在遊戲庫右鍵 Stick RPG 2 → 內容 → 已安裝檔案 → 驗證遊戲檔案完整性

還原成乾淨的 Steam 安裝後再執行安裝器。

## 存檔

- 新的獨立資料夾可能會使用不同的 Flash Player 儲存路徑；你在原版的存檔不一定會出現在繁中 HD 版，繁中 HD 版的進度也不一定回到原版。
- A／B 模式使用不同的啟動器執行檔，儲存位置也可能不同。
- 本版本不處理存檔連結、雲端存檔或存檔移轉。
- 原版存檔不會被刪除。

## 已知限制

- 只支援 Steam 版 `Stick RPG 2 Director's Cut 1.0.0.0`；版本不同時安裝器會中止。
- v0.2.0 僅做繁中化與 HD 化，沒有連接 Steam overlay、沒有存檔移轉，也沒有修改遊戲玩法。
- 本專案不提供遊戲本體，不能脫離正版遊戲獨立散布；遊戲內容仍屬 XGen Studios 所有。
- B 模式直接使用官方 Flash Player；A 模式會修改你本機下載的 Adobe Flash Player。請自行確認符合 Adobe 的授權條款。
- 安裝器使用 Windows 內建的 PowerShell；安裝時可能出現防毒或 SmartScreen 警告。
- 如同大多數 patch-only 專案，第一次執行時請確認防毒掃描結果；原始碼、manifest 與 SHA256 都可在此 repo 檢查。

## 移除

1. 關閉遊戲。
2. 刪除 `%USERPROFILE%\StickRPG2_ZH_HD` 資料夾。
3. 刪除桌面上的「Stick RPG 2 繁中 HD版」捷徑。

原版 Steam 安裝與原版存檔不會受到影響。

## 驗證與版本資訊

- v0.2.0 的版本、原始檔／最終檔與 patch SHA256 記錄在 `tools/patch_manifest_hd.json`。
- 五個目標檔、HD patch 大小與策略見 [docs/PATCHES.md](docs/PATCHES.md)。
- 測試紀錄與尚未涵蓋項目見 [docs/VERIFICATION.md](docs/VERIFICATION.md)。
- v0.2.0 使用 xdelta3 3.1.0；授權與來源見 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。
- v0.1.0 的版本與 patch 資訊記錄在 `tools/patch_manifest.json`。

## 授權與致謝

- 本專案的安裝器、啟動器、文件與原創漢化資料以 MIT License 釋出；見 [LICENSE](LICENSE)。
- HD 貼圖與 `projector.patch` 來自 **rebane2001/StickRPG2-HD v1.0.3**（Unlicense）；見 [licenses/HD-MOD-UNLICENSE.txt](licenses/HD-MOD-UNLICENSE.txt)。
- xdelta3 授權與對應原始碼見第三方聲明。
- 官方 Adobe Flash Player 不在本專案或 Release ZIP 中；安裝器只會從公開存檔下載官方檔案。Adobe Flash Player 屬 Adobe 的產品。
- 原版《Stick RPG 2》與所有相關素材、商標與遊戲內容仍屬 **XGen Studios, Inc.** 所有；本專案不是 XGen Studios 官方發布，也不包含遊戲本體。原版權利不因本 repo 的 MIT License 而改變。
- 感謝 XGen Studios 製作了這款遊戲。
