# Stick RPG 2 繁體中文化（非官方 patch-only 測試版）

這是給 **已購買正版 Steam 版《Stick RPG 2 Director's Cut》** 玩家使用的非官方繁體中文化工具。

本專案與 Release ZIP **不包含遊戲本體、原版 exe、完整 SWF 或完整 XML**。安裝器會使用你自己 Steam 安裝中的原版遊戲擷取工作資料，套用 `xdelta` patch，並建立一個獨立的繁中版遊戲資料夾；原版 Steam 安裝不會被覆蓋。

> 目前是 **v0.1.0 初始測試版**。如果你是來測試的玩家，請把遇到的問題、Steam 遊戲完整性狀態與錯誤訊息回報到這個 repo 的 Issues。

## 需求

- Windows 10／11（x64）
- 已從 Steam 購買並安裝 **Stick RPG 2 Director's Cut**（Steam App ID：`307640`），版本 `1.0.0.0`
- 原版主程式 `Stick RPG 2 Director's Cut.exe` 的 SHA256 必須是：
  `2BDE20D37E45EA5AC1D517D55A89241250718F213F615982171AAD28B9B56A06`
- Steam 能正常啟動遊戲；建議先開啟 Steam 並登入
- 不需要系統管理員權限
- 安裝時會暫時啟動原版遊戲來擷取資料，安裝器會在擷取完成後自動關閉它

## 安裝

1. 從 GitHub Releases 下載 `StickRPG2-ZH-v0.1.0.zip`，完整解壓縮到一個資料夾。
2. 確認沒有正在執行的 Stick RPG 2。
3. 雙擊 `install_stickrpg2_zh.bat`。
4. 安裝器會：
   - 從 Steam 的安裝資訊尋找 Stick RPG 2（找不到時會請你選取遊戲資料夾）
   - 驗證原版主程式的 SHA256
   - 用原版 exe 搭配專用 TEMP 擷取 runtime，共約 70 個以上檔案
   - 驗證五個原始目標檔的 SHA256
   - 套用五個 `xdelta` patch，並驗證五個最終 SHA256
   - 預設安裝到 `%USERPROFILE%\StickRPG2_ZH`
   - 複製你自己的原版 exe 到獨立資料夾，建立啟動器與桌面捷徑
5. 安裝完成後，雙擊桌面捷徑「Stick RPG 2 繁中版」或資料夾中的 `Run_StickRPG2_ZH.cmd` 開始玩。

安裝器預設會建立桌面捷徑；不要捷徑時可執行：

```text
install_stickrpg2_zh.bat -NoShortcut
```

進階參數（給測試／除錯用）：`-GameDir "<遊戲資料夾>"`、`-InstallDir "<安裝位置>"`、`-ShortcutDir "<捷徑資料夾>"`、`-Force`、`-NoDialog`、`-KeepStaging`。

## 重要：Steam 遊戲檔案損壞／被其他 mod 改過

如果 Stick RPG 2 的 Steam 資料夾只剩 `original.exe`、缺少 `Stick RPG 2 Director's Cut.exe`，或你曾安裝過其他 mod，安裝器會拒絕繼續。這是刻意設計：`original.exe` 是其他工具留下的備份，不能當成完整安裝。

請在 Steam：

> 在遊戲庫右鍵 Stick RPG 2 → 內容 → 已安裝檔案 → 驗證遊戲檔案完整性

還原成乾淨的 Steam 安裝後再執行安裝器。

## 安裝後的資料夾

```text
%USERPROFILE%\StickRPG2_ZH\
├─ Run_StickRPG2_ZH.cmd
├─ game\
│  └─ Stick RPG 2 Director's Cut.exe   （從你自己的原版安裝複製）
├─ runtime\                             （原版擷取 + 五個已套 patch 的目標檔）
├─ tools\run.ps1
├─ README.txt
├─ VERSION.txt
├─ LICENSE
└─ THIRD-PARTY-NOTICES.md
```

- `runtime\` 內的五個目標檔安裝後會設為唯讀，避免遊戲執行時覆寫。
- 啟動器會把 `TEMP`／`TMP` 指向 `runtime\`，再用你自己複製出來的原版 exe 啟動；這是本專案已測試過的運作方式。
- 原版 Steam 遊戲資料夾不會被安裝器修改。

## 存檔

- 新的獨立資料夾可能會使用不同的 Flash Player 儲存路徑；你在原版的存檔不一定會出現在繁中版，繁中版的進度也不一定回到原版。
- 本版本不處理存檔連結、雲端存檔或存檔移轉。
- 原版存檔不會被刪除。

## 已知限制

- 只支援 Steam 版 `Stick RPG 2 Director's Cut 1.0.0.0`；版本不同時安裝器會中止。
- 目前漢化刻意保留以下英文：賭場的美術字（例如 `BET`、`Deal`、`Back`、`GO`、賽馬名稱／賠率、`ROULETTE` 等）、版本／品牌／作者、NPC 人名、除錯用 `trace` 字串與標題畫面英文。
- 不支援 HD 化、Steam overlay、解析度／全螢幕修改。
- 沒有遊戲本體，不能脫離正版遊戲獨立散布；遊戲內容仍屬 XGen Studios 所有。
- 初始測試版可能遇到防毒或 SmartScreen 警告；本工具不含遊戲本體，原始碼與雜湊都可在 repo 中檢查。
- 安裝器需要 PowerShell（Windows 內建）。

## 移除

1. 關閉遊戲。
2. 刪除 `%USERPROFILE%\StickRPG2_ZH` 資料夾。
3. 刪除桌面上的「Stick RPG 2 繁中版」捷徑。

原版 Steam 安裝與原版存檔不會受到影響。

## 驗證與版本資訊

- 版本與原始檔／最終檔 SHA256 記錄在 `tools/patch_manifest.json`。
- 原始版本與最終版本的 hashes、patch 產生方式見 [docs/PATCHES.md](docs/PATCHES.md)。
- 測試紀錄見 [docs/VERIFICATION.md](docs/VERIFICATION.md)。
- 安裝器使用 xdelta3 3.1.0；授權與來源見 [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。

## 測試狀態（v0.1.0）

- 已在以原版 exe 擷取的乾淨原版檔案上驗證：五個原始 hash、patch 往返、五個最終 hash，以及安裝器建立獨立資料夾與啟動器。
- 安裝後的啟動器經實測可啟動遊戲並進入中文「移民身分識別卡」畫面；相同啟動方式在開發原型中也已到過標題畫面。
- Release ZIP 解壓後以 `install_stickrpg2_zh.bat` 安裝的流程也已驗證，安裝後啟動器可正常啟動遊戲。
- 尚未在全新、完整的 Steam 安裝上進行最終驗證；這部分請測試者在乾淨安裝上確認。若原版主程式或擷取到的五個原始檔 hash 不符，安裝器會中止而不是硬套 patch。

## 授權與致謝

- 本專案的安裝器、啟動器、文件與原創漢化資料以 MIT License 釋出；見 [LICENSE](LICENSE)。
- 原版《Stick RPG 2》與所有相關素材、商標與遊戲內容仍屬 **XGen Studios, Inc.** 所有；本專案不是 XGen Studios 官方發布，也不包含遊戲本體。原版權利不因本 repo 的 MIT License 而改變。
- 感謝 XGen Studios 製作了這款遊戲。
- 參考了 `rebane2001/StickRPG2-HD` 的 patch-only 發布模式；本專案未包含 HD mod 的原始碼或素材。
- xdelta3 授權與原始碼資訊見第三方聲明。
