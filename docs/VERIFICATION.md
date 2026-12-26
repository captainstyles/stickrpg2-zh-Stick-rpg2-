# 驗證紀錄

日期：2026-12-26

本文件記錄 v0.2.0 HD 繁中版與 v0.1.0 標準繁中版在開發環境中的驗證。所有遊戲內容均來自擁有者自備的原版 Stick RPG 2 Director's Cut 1.0.0.0。

## v0.2.0 HD 繁中版

### 使用的原版基準

- 原版主程式：`Stick RPG 2 Director's Cut.exe`，SHA256 `2BDE20D37E45EA5AC1D517D55A89241250718F213F615982171AAD28B9B56A06`
- 以擁有者自備的原版主程式建立最小遊戲 fixture，再用原版 exe 搭配空白 TEMP 擷取；取得 76 個原始頂層檔案。
- 五個原始目標檔、patch 檔與最終檔的 SHA256 均以 manifest 驗證。

### 通過的測試

#### 1. 原版 → HD 繁中 patch 往返

- v0.2.0 直接從 Steam 原版產生 HD 繁中 patch，不需要先安裝 HD mod 或 v0.1.0 漢化。
- 以 xdelta3 3.1.0 建立兩個大型 SWF patch 與三個 XML patch；套回原版後，五個輸出 SHA256 全部等於最終版本。
- manifest 中的 patch SHA256、patch 大小、原始檔 SHA256、最終檔 SHA256、xdelta3 hash 與 projector patch hash 全部一致。

#### 2. 安裝器 helper 與政策

- 19 項 helper 檢查全部通過：模式預設、A/B 選擇、輸入驗證、安裝目標政策、launcher spec、finalize bytes。
- `-NoDialog` 在沒有指定模式時預設 B；互動模式空白輸入也解析為 B。
- 安裝路徑位於 Steam 遊戲資料夾內時拒絕；既有 `edition=hd` 資料夾會要求確認；未知非空資料夾未加 `-Force` 時拒絕。

#### 3. B 模式整合

- 以最小原版 fixture、官方 Flash Player 本機檔案與最終 patch 執行 B 模式安裝：exit 0。
- 五個最終目標檔 hash 正確；`flashplayer_32_sa.exe` 存在且 hash 正確；不安裝品牌化 exe。
- `VERSION.txt` 含 `edition=hd`、`launcher_mode=B`；啟動檔、`tools\run_hd.ps1` 與授權資料夾都存在。
- 資料排列（`data\`、`data\combat\`、`maps\559\`）與 `racer-attributes.txt`、`srpg2_data.xml` 等位置正確。
- 對已辨識資料夾在 `-NoDialog` 且未加 `-Force` 時拒絕覆蓋，原內容保留；未知非空資料夾未加 `-Force` 時也拒絕。

#### 4. A 模式與失敗情境

- A 模式安裝：exit 0；建立 `Stick RPG 2 HD.exe`，SHA256 等於 `1993A96661CB17DF08637EEEBAE9C087BBE3AA13FA59DDFC78DD9EB3707F0016`。
- A 模式不安裝官方 `flashplayer_32_sa.exe`；`VERSION.txt` 含 `edition=hd`、`launcher_mode=A`。
- 預設模式（不傳 `-LauncherMode`、搭配 `-NoDialog`）安裝為 B，官方 Flash Player 存在且品牌化 exe 不存在。
- 無效的 `-LauncherMode`、錯誤的 Flash Player、錯誤的原版主程式、被改壞的 patch hash、被改壞的 base hash，均以非 0 結束，且沒有留下部分安裝資料夾。

#### 5. 啟動器與互動流程

- 以安裝後的 B 模式 `Run_StickRPG2_ZH_HD.cmd` 啟動，視窗標題為 `Adobe Flash Player 32`；啟動程序為 `flashplayer_32_sa.exe`。
- 以安裝後的 A 模式 `Run_StickRPG2_ZH_HD.cmd` 啟動，視窗標題為 `Stick RPG 2 HD`；啟動程序為 `Stick RPG 2 HD.exe`。
- 不傳 `-NoDialog`、不傳 `-LauncherMode`，以 stdin 輸入 Enter，安裝結果為 B 模式。
- 同一互動方式輸入 `A`，安裝結果為 A 模式。
- A 模式以自訂 `-ShortcutDir` 建立捷徑；捷徑的 TargetPath 指向 `Run_StickRPG2_ZH_HD.cmd`，WorkingDirectory 指向安裝資料夾。
- 安裝後的 `licenses\` 內含 HD mod 的 Unlicense 文件。

#### 6. Release ZIP

- `release/StickRPG2-ZH-HD-v0.2.0.zip` 解壓後頂層資料夾為 `StickRPG2-ZH-HD-v0.2.0`。
- ZIP 含安裝器、manifest、xdelta3、`projector.patch`、兩個大型 HD patch、三個 XML patch、tools、README、LICENSE、THIRD-PARTY-NOTICES、licenses、docs 與 xdelta3 對應原始碼。
- ZIP 不含遊戲本體 exe、完整 `dat.swf`／`Minigames.swf`、runtime、Adobe Flash Player、v0.1.0 installer、v0.1.0 大型 SWF patch，也不含開發者工作區路徑。
- 以解壓後的安裝器執行 A 模式、預設 B 模式與失敗情境測試，全部通過；兩個安裝結果的 `Run_StickRPG2_ZH_HD.cmd` 都可啟動遊戲並確認視窗標題。

### 尚未涵蓋（v0.2.0）

- 在本開發環境以 curl 連線 archive.org 下載官方 Flash Player 時，schannel 回報 `SEC_E_NO_CREDENTIALS`，因此 **HTTPS 下載成功的端到端流程**尚未實測。測試使用本機既有的官方 `flashplayer_32_sa.exe`，並以 `-FlashPlayerPath` 走過同一條 hash 驗證與安裝流程；下載失敗時安裝器會提示改用 `-FlashPlayerPath`。
- 尚未在全新、完整的真實 Steam 安裝上進行最終自動偵測與一鍵安裝；本次以擁有者自備的原版主程式建立最小 fixture。
- 實際桌面捷徑寫入僅以自訂 `-ShortcutDir` 驗證；沒有在真實桌面留下捷徑。
- 不同 Windows 版本、不同防毒軟體與使用者存檔路徑的相容性。
- 存檔移轉、雲端存檔、Steam overlay 與全螢幕／解析度調整不在支援範圍。

## v0.1.0 標準繁中版（既有）

v0.1.0 的 Release ZIP 與安裝流程在 v0.2.0 工作期間重新進行了一次冒煙安裝。

### 使用的原版基準

- 原版主程式：`Stick RPG 2 Director's Cut.exe`，SHA256 `2BDE20D37E45EA5AC1D517D55A89241250718F213F615982171AAD28B9B56A06`
- 以原版 exe 搭配空白 TEMP 擷取，取得 76 個原始頂層檔案；五個目標檔的 SHA256 與原始 dump 一致。

### 通過的測試

#### 1. 原始 runtime 擷取

- 在空白 TEMP 啟動原版 exe，12 秒內取得 76 個檔案與暫存鎖定資料夾。
- `dat.swf`、`Minigames.swf`、`srpg2_data.xml`、`srpg2_achievements.xml`、`srpg2_item_data.xml` 的 SHA256 均與原始基準一致。

#### 2. xdelta patch 往返

- 以 xdelta3 3.1.0 建立五個 patch。
- 對原版五檔套用 patch 後，輸出 SHA256 全部等於最終版本（見 `tools/patch_manifest.json`）。
- patch 檔案本身的 SHA256 也記錄在 manifest，安裝器套用前會驗證。

#### 3. 安裝器失敗情境

- 在目前只剩 `original.exe` 與損壞 Flash Player 檔案的 Steam 資料夾上執行時，安裝器辨識出缺少主程式並中止，未修改該資料夾。
- 在缺少主程式的模擬來源上，也以非 0 結束碼中止。

#### 4. 安裝器成功情境

- 建立只包含原版主程式的模擬乾淨遊戲來源。
- 安裝器成功：擷取原始 runtime → 驗證五個原始 hash → 套用五個 patch → 驗證五個最終 hash → 建立獨立 `StickRPG2_ZH` 資料夾。
- 安裝後 runtime 的五個目標檔 SHA256 與最終版本一致，並設為唯讀。
- 來源遊戲資料夾未被修改；安裝器只讀取原版 exe，並把擷取資料寫入專用暫存資料夾。

#### 5. 啟動器

- 以安裝後產生的 `Run_StickRPG2_ZH.cmd` 啟動成功，遊戲程序視窗標題為 `Stick RPG 2`。
- 可進入中文「移民身分識別卡」畫面。
- 開發原型中以相同原版 exe／TEMP 注入方式，也已確認可到標題畫面。

#### 6. 批次入口與捷徑

- `install_stickrpg2_zh.bat` 的參數轉送與安裝流程已測試成功。
- 以自訂 `-ShortcutDir` 測試時，捷徑的 target、working directory、icon 均正確指向安裝結果。
- 真實桌面捷徑建立因開發環境的檔案權限限制而未在此環境直接測得；安裝器在失敗時會退回並提示改用 `Run_StickRPG2_ZH.cmd`。

#### 7. Release ZIP

- 以解壓後的 `install_stickrpg2_zh.bat` 對模擬乾淨原版來源執行安裝，成功完成擷取、patch、建立資料夾、啟動器與自訂資料夾捷徑。
- 安裝後的五個目標檔 SHA256 全部等於最終版本，且為唯讀。
- 以 Release ZIP 安裝出來的 `Run_StickRPG2_ZH.cmd` 啟動成功，遊戲程序視窗標題為 `Stick RPG 2`。
- ZIP 中沒有遊戲 exe、原版 SWF 或完整 XML；只有安裝器、xdelta3、授權文件與五個 `.zhpatch`。

### 本次 v0.1.0 冒煙結果

- `release/StickRPG2-ZH-v0.1.0.zip` 的 SHA256 仍為 `7936d68a5f2d857e4378cb46108b17232c712ba7d6968285c7d56a3e1a7f395a`。
- 解壓後對最小原版 fixture 執行 v0.1.0 安裝器：exit 0。
- 五個最終目標檔 SHA256 全部正確；`Run_StickRPG2_ZH.cmd`、`game\Stick RPG 2 Director's Cut.exe`、`tools\run.ps1` 與 `VERSION.txt` 均存在。

### 尚未涵蓋（v0.1.0）

- 在全新、完整的 Steam 安裝上進行最終自動偵測與一鍵安裝測試。
- 在真實桌面上寫入捷徑（開發環境的權限限制導致此項改以自訂 `-ShortcutDir` 驗證）。
- 實際玩家的 Steam 存檔路徑／存檔連結。
- 不同 Windows 版本與不同防毒軟體的相容性。

若原版主程式或擷取出的五個原始檔 hash 不符，安裝器會拒絕安裝，而不是覆蓋或硬套 patch。
