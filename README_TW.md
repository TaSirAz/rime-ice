# 雾凇拼音臺灣版

在 Windows 的[小狼毫](https://rime.im/download/)上打臺灣用字、用詞，預設繁體、每頁 9 個候選。

## 安裝到新電腦

1. 安裝[小狼毫](https://rime.im/download/)（測試版本 0.17.4）和 [Git](https://git-scm.com/download/win)。
2. 開 PowerShell，依序執行：

   ```powershell
   git clone --depth 1 -b taiwan-phrases https://github.com/TaSirAz/rime-ice.git "$HOME\rime-ice"
   ```

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$HOME\rime-ice\deploy.ps1"
   ```

3. 看到 `Done.` 就完成了。按 `Win+空格` 切到小狼毫，輸入 `jianbao`，第一個應該是「健保」。

## 更新

```powershell
git -C "$HOME\rime-ice" pull
```

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\rime-ice\deploy.ps1"
```

腳本只覆蓋有變動的檔案，舊檔移到 `%APPDATA%\Rime\backup-日期`。
已學會的詞（`*.userdb`）、選過的字形和 `custom_phrase.txt` 都不會動。

## 和上游不同的地方

| 功能 | 說明 | 檔案 |
|---|---|---|
| 全形／半形 | `Shift+空格` 只切換標點，英數和空格固定半形 | `default.custom.yaml`、`rime_ice.custom.yaml` |
| 臺灣字形 | 用小狼毫內建的 OpenCC 轉換，已是繁體的詞不再轉 | `lua/tw_form.lua` |
| 記住字形 | 選過「髮」「很讚」，下次就排第一 | `lua/tw_form.lua` |
| 長句選字 | 輸入三個字以上時，第一頁從第 6 個起放 3 個單字 | `lua/tw_form.lua` |
| 臺灣詞庫 | 臺灣詞與讀音，例如「健保」、垃圾 `le se` | `cn_dicts/tw_*.dict.yaml` |

## 自己調整

- **加詞：** 寫進 `cn_dicts/tw_common.dict.yaml`，格式是「詞、拼音、權重」，中間用 Tab 隔開。
- **改預設字形：** 改 `lua/tw_form.lua` 開頭的對照表。
- **清掉記住的字形：** 刪除 `%APPDATA%\Rime\tw_form_memory.txt`。

改完再執行一次 `deploy.ps1`。

## 把學過的詞帶到另一臺電腦

兩臺的 `%APPDATA%\Rime\installation.yaml` 都加一行 `sync_dir`，指向同一個私人雲端資料夾：

```yaml
sync_dir: 'D:\MyCloud\RimeSync'
```

然後在小狼毫選單執行「用戶資料同步」，先在舊電腦做，雲端傳完再到新電腦做。
選過的字形不在同步範圍內，要帶過去請複製 `tw_form_memory.txt`。
同步資料包含你打過的詞，不要放進公開的地方。

## 資料來源

- `tw_words`：[小麥注音](https://github.com/openvanilla/McBopomofo)（MIT，見 `others/licenses/McBopomofo.txt`）
- `tw_phrases`：[OpenCC](https://github.com/BYVoid/OpenCC)（Apache-2.0），可用 `tools/update_tw_phrases.ps1` 重新產生，需先 `py -m pip install pypinyin==0.55.0`
