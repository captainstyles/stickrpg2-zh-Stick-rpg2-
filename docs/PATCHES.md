# Patch 說明與雜湊

本專案採 patch-only 方式釋出。安裝器會從玩家自己的 Steam 原版遊戲擷取原始 runtime，確認原始檔 hash 後套用 `xdelta3` patch。

## 原始版本

原始目標檔由原版 exe 搭配空白 `TEMP` 擷取；擷取出的五個檔 SHA256 與原始 `dump` 一致。

| 檔案 | 原始 SHA256 |
|---|---|
| `dat.swf` | `C8D3DDD7CD12075DED341560B96FA1F4865B6133B59246D4EAE42DF8AC311EC1` |
| `Minigames.swf` | `99A7804A95FE1134D2F119F5E76A31C7F63FCF1184B3EE4B663EE48F9B94AE2F` |
| `srpg2_data.xml` | `D18992893C64E623D918DEDDE06DC736FC053ADB0D284C54A19041AF08D12BBB` |
| `srpg2_achievements.xml` | `B0A96D406A972CF0D0BBCD3487FC67C5474E01416C611DFF92FF33DF42360CB1` |
| `srpg2_item_data.xml` | `F7213E28C790493558C992F4D9F850849324C9C691116AA76F75C709B9A8F9E3` |

## v0.2.0 HD 繁中版（原版 → HD 繁中）

v0.2.0 直接從 Steam 原版套用到 HD 繁中版；**不需要先安裝 StickRPG2-HD mod，也不需要先安裝 v0.1.0 漢化 patch**。大型 HD SWF patch 只隨 Release ZIP 發佈，不提交到 git；這個 repository 只保存 manifest、小型 projector patch 與 XML patch。

| 檔案 | 最終 SHA256 |
|---|---|
| `dat.swf` | `8E7D1A3E7F110AFA1376284917AB7529AC515C8B9BB16EABC28C580FBA25CD1B` |
| `Minigames.swf` | `8A0F76349F20AED7251002A2E5B71E26BE6895C41621EB9C68C256EB55D017D6` |
| `srpg2_data.xml` | `874DB86A548282B8F0AC14F57485BB634DDAA2C6FC03A6CD7B3B490C9AFB27F5` |
| `srpg2_achievements.xml` | `DDE496AC83BACD6A6DB3FEBA0A432C45C3476315A88E5C62B7C859805DBB3161` |
| `srpg2_item_data.xml` | `4322404D22CBF74112A6B8DB3DFAABBF5D0047CA8E0A0DF1D8DF62F599F12586` |

| 目標檔案 | patch 路徑 | patch bytes | patch SHA256 |
|---|---|---:|---|
| `dat.swf` | `patch_hd/dat.swf.hdzhpatch` | 97,657,336 | `2A35E44055B4F09197BE3E22E2D1D1B289D7AE1A26F0B4553EB79FA8234A30D1` |
| `Minigames.swf` | `patch_hd/Minigames.swf.hdzhpatch` | 55,953,115 | `CFE4EA414B027210EEFDF53B9144E5736D3F14CE9DEEE2472AC08BA0DE554C2E` |
| `srpg2_data.xml` | `patch/srpg2_data.xml.zhpatch` | 100,678 | `83B69C9FF364CE1732737DEC6EE147AD7C02B12F4100465A28A81C14DBE11774` |
| `srpg2_achievements.xml` | `patch/srpg2_achievements.xml.zhpatch` | 1,331 | `03640E09F5F6F6B7142C976C0DA09D3E34C35E3FB390DCE384541D7CE9456D6A` |
| `srpg2_item_data.xml` | `patch/srpg2_item_data.xml.zhpatch` | 8,186 | `DEC5EF18F21376F17A8C939A1C3CD27D628EF5115DDF331E2F67939C33FC5FF5` |

完整資訊記錄在 `tools/patch_manifest_hd.json`。兩個大型 HD patch 合計 153,610,451 bytes（約 146.5 MiB）。

### A 模式 projector patch

`tools/hd/projector.patch` 來自 StickRPG2-HD v1.0.3，大小 50,922 bytes，SHA256 `7A7D6628690281AE4F6421F8E8EA0C7A613BC80F1108445AAD18CC2801E1A010`。A 模式會用它把官方 Flash Player 轉成 `Stick RPG 2 HD.exe`，再加上原版 shell 與 finalize 資料，最後驗證 brand exe 的 SHA256 `1993A96661CB17DF08637EEEBAE9C087BBE3AA13FA59DDFC78DD9EB3707F0016`。

## v0.1.0 標準繁中版

| 檔案 | 最終 SHA256 |
|---|---|
| `dat.swf` | `8B4F3360985E2949A1A9CC3386F8D997036644EAE272FDDB0ABED7D2DAA09960` |
| `Minigames.swf` | `29FCF83D0B8AEBB598197F3CC01DDF1CDADA5D3598B3421DB603A6AD909FB6C7` |
| `srpg2_data.xml` | `874DB86A548282B8F0AC14F57485BB634DDAA2C6FC03A6CD7B3B490C9AFB27F5` |
| `srpg2_achievements.xml` | `DDE496AC83BACD6A6DB3FEBA0A432C45C3476315A88E5C62B7C859805DBB3161` |
| `srpg2_item_data.xml` | `4322404D22CBF74112A6B8DB3DFAABBF5D0047CA8E0A0DF1D8DF62F599F12586` |

## 產生方式

以 xdelta3 3.1.0 產生：

```text
xdelta3.exe -e -s <原始檔> <最終檔> <patch檔>
```

套用：

```text
xdelta3.exe -d -s <原始檔> <patch檔> <輸出檔>
```

完整 patch 雜湊、原始檔雜湊與最終檔雜湊記錄在兩個 manifest：`tools/patch_manifest.json`（v0.1.0）與 `tools/patch_manifest_hd.json`（v0.2.0）。安裝器會先比對原始與最終 SHA256，任何不符就中止。

`dat.swf.hdzhpatch` 與 `Minigames.swf.hdzhpatch` 的檔案大小接近最終 SWF；這是因為漢化與 HD 貼圖改動了大量文字與圖片資料。它們仍是需要原始檔的 delta patch，不是可直接執行的遊戲本體。

## 不包含的內容

- 沒有原始遊戲 exe。
- 沒有完整最終 SWF／XML。
- 沒有 Adobe Flash Player 執行檔。
- 沒有遊戲地圖、戰鬥資料或其他 runtime 檔案；那些由玩家自己的原版遊戲擷取。
- v0.2.0 的大型 HD patch 不在 git repository 中，只隨 Release ZIP 發佈。
