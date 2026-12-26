# 漢化 patch 說明

本專案採 patch-only 方式釋出。`patch/` 內是五個 `xdelta3` patch；安裝器會從玩家自己的 Steam 原版遊戲擷取原始 runtime，確認原始檔 hash 後套用。

## 原始版本

原始目標檔由原版 exe 搭配空白 `TEMP` 擷取；擷取出的五個檔 SHA256 與原始 `dump` 一致。

| 檔案 | 原始 SHA256 |
|---|---|
| `dat.swf` | `C8D3DDD7CD12075DED341560B96FA1F4865B6133B59246D4EAE42DF8AC311EC1` |
| `Minigames.swf` | `99A7804A95FE1134D2F119F5E76A31C7F63FCF1184B3EE4B663EE48F9B94AE2F` |
| `srpg2_data.xml` | `D18992893C64E623D918DEDDE06DC736FC053ADB0D284C54A19041AF08D12BBB` |
| `srpg2_achievements.xml` | `B0A96D406A972CF0D0BBCD3487FC67C5474E01416C611DFF92FF33DF42360CB1` |
| `srpg2_item_data.xml` | `F7213E28C790493558C992F4D9F850849324C9C691116AA76F75C709B9A8F9E3` |

## 最終版本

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

完整 patch 雜湊、原始檔雜湊與最終檔雜湊記錄在 `tools/patch_manifest.json`。安裝器會先比對原始與最終 SHA256，任何不符就中止。

`dat.swf.zhpatch` 與 `Minigames.swf.zhpatch` 的檔案大小接近最終 SWF；這是因為漢化改動了大量文字與圖片資料。它們仍是需要原始檔的 delta patch，不是可直接執行的遊戲本體。

## 不包含的內容

- 沒有原始遊戲 exe。
- 沒有完整最終 SWF／XML。
- 沒有遊戲地圖、戰鬥資料或其他 runtime 檔案；那些由玩家自己的原版遊戲擷取。
