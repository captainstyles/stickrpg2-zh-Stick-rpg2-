# v0.1.0 驗證紀錄

日期：2026-12-26

本文件記錄 v0.1.0 在開發環境中的驗證。所有遊戲內容均來自擁有者自備的原版 Stick RPG 2 Director's Cut 1.0.0.0。

## 使用的原版基準

- 原版主程式：`Stick RPG 2 Director's Cut.exe`，SHA256 `2BDE20D37E45EA5AC1D517D55A89241250718F213F615982171AAD28B9B56A06`
- 以原版 exe 搭配空白 TEMP 擷取，取得 76 個原始頂層檔案；五個目標檔的 SHA256 與原始 dump 一致。

## 通過的測試

### 1. 原始 runtime 擷取

- 在空白 TEMP 啟動原版 exe，12 秒內取得 76 個檔案與暫存鎖定資料夾。
- `dat.swf`、`Minigames.swf`、`srpg2_data.xml`、`srpg2_achievements.xml`、`srpg2_item_data.xml` 的 SHA256 均與原始基準一致。

### 2. xdelta patch 往返

- 以 xdelta3 3.1.0 建立五個 patch。
- 對原版五檔套用 patch 後，輸出 SHA256 全部等於最終版本（見 `tools/patch_manifest.json`）。
- patch 檔案本身的 SHA256 也記錄在 manifest，安裝器套用前會驗證。

### 3. 安裝器失敗情境

- 在目前只剩 `original.exe` 與損壞 Flash Player 檔案的 Steam 資料夾上執行時，安裝器辨識出缺少主程式並中止，未修改該資料夾。
- 在缺少主程式的模擬來源上，也以非 0 結束碼中止。

### 4. 安裝器成功情境

- 建立只包含原版主程式的模擬乾淨遊戲來源。
- 安裝器成功：擷取原始 runtime → 驗證五個原始 hash → 套用五個 patch → 驗證五個最終 hash → 建立獨立 `StickRPG2_ZH` 資料夾。
- 安裝後 runtime 的五個目標檔 SHA256 與最終版本一致，並設為唯讀。
- 來源遊戲資料夾未被修改；安裝器只讀取原版 exe，並把擷取資料寫入專用暫存資料夾。

### 5. 啟動器

- 以安裝後產生的 `Run_StickRPG2_ZH.cmd` 啟動成功，遊戲程序視窗標題為 `Stick RPG 2`。
- 可進入中文「移民身分識別卡」畫面。
- 開發原型中以相同原版 exe／TEMP 注入方式，也已確認可到標題畫面。

### 6. 批次入口與捷徑

- `install_stickrpg2_zh.bat` 的參數轉送與安裝流程已測試成功。
- 以自訂 `-ShortcutDir` 測試時，捷徑的 target、working directory、icon 均正確指向安裝結果。
- 真實桌面捷徑建立因開發環境的檔案權限限制而未在此環境直接測得；安裝器在失敗時會退回並提示改用 `Run_StickRPG2_ZH.cmd`。

### 7. Release ZIP

- 以解壓後的 `install_stickrpg2_zh.bat` 對模擬乾淨原版來源執行安裝，成功完成擷取、patch、建立資料夾、啟動器與自訂資料夾捷徑。
- 安裝後的五個目標檔 SHA256 全部等於最終版本，且為唯讀。
- 以 Release ZIP 安裝出來的 `Run_StickRPG2_ZH.cmd` 啟動成功，遊戲程序視窗標題為 `Stick RPG 2`。
- ZIP 中沒有遊戲 exe、原版 SWF 或完整 XML；只有安裝器、xdelta3、授權文件與五個 `.zhpatch`。

## 尚未涵蓋

- 在全新、完整的 Steam 安裝上進行最終自動偵測與一鍵安裝測試。
- 在真實桌面上寫入捷徑（開發環境的權限限制導致此項改以自訂 `-ShortcutDir` 驗證）。
- 實際玩家的 Steam 存檔路徑／存檔連結。
- 不同 Windows 版本與不同防毒軟體的相容性。

若原版主程式或擷取出的五個原始檔 hash 不符，安裝器會拒絕安裝，而不是覆蓋或硬套 patch。
