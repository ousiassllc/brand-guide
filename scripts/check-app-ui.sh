#!/usr/bin/env bash
# check-app-ui.sh — Issue #20（線ではなく濃さで面を分ける・文字の段・余白と丸み）と #96（文字 5 段・ウェイトは最大 600）の回帰チェック。
# あわせて、#100（ダークのページ背景はインク #0e0e0e に光・フェード・粒を重ねた地・浮かぶ面だけガラス・一覧と表は不透明・ライトは変えない・--mute 4.5:1）を見る。
# あわせて、#86（tokens-preview の使い分け表 .ut の行の区切りは --line-soft・th は 400 / 13px / --mute）とフィルタチップ .fchip.on の選択を見る。
# 依存なし（grep・awk と exit code のみ）。使い方: scripts/check-app-ui.sh [リポジトリルート]
set -u
. "$(dirname "$0")/lib.sh"
need "$idx" "$prev"

# 節だけを取り出す（他の節の同じ語で誤って通らないように）
au=$(sec app-ui)
inau() { intext "$1" "$au" "$2"; }
pv=$(secp app-ui)
inpv() { intext "$1" "$pv" "$2"; }

# (1) 節の有無・導線
[ -n "$au" ] && ok 'index.html に #app-ui 節がある' || ng 'index.html に #app-ui 節がない'
[ -n "$pv" ] && ok 'tokens-preview.html に #app-ui 節がある' || ng 'tokens-preview.html に #app-ui 節がない'
chk '先頭のジャンプ導線に #app-ui がある' '<a href="#app-ui">アプリ UI</a>' "$idx"
order=$(grep -n -o '<section id="typography"\|<section id="app-ui"\|<section id="ui-draft"' "$idx" | cut -d: -f2- | tr '\n' ' ')
[ "$order" = '<section id="typography" <section id="app-ui" <section id="ui-draft" ' ] && ok '節の順は 文字 → アプリ UI → UI部品' || ng "節の順が違う: $order"

# (2) トークン: 値（ライト／ダーク）
chk '--surface-sel Light #ebebea' '^:root\{[^}]*--surface-sel:#ebebea' "$idx"
chk '--surface-sel Dark #2a2a2a'  '^\[data-theme=dark\]\{[^}]*--surface-sel:#2a2a2a' "$idx"
chk '--surface-sel Light #ebebea（tokens-preview）' '^:root,\[data-theme=light\]\{[^}]*--surface-sel:#ebebea' "$prev"
chk '--surface-sel Dark #2a2a2a（tokens-preview）'  '^\[data-theme=dark\]\{[^}]*--surface-sel:#2a2a2a' "$prev"
chk '--row-hover Light #f5f5f4 / Dark #2a2a2a（index）' '^:root\{[^}]*--row-hover:#f5f5f4' "$idx"
chk '--row-hover Dark #262624（index・#100）'          '^\[data-theme=dark\]\{[^}]*--row-hover:#262624' "$idx"
chk '--row-hover Light #f5f5f4（tokens-preview）'      '^:root,\[data-theme=light\]\{[^}]*--row-hover:#f5f5f4' "$prev"
chk '--row-hover Dark #262624（tokens-preview・#100）' '^\[data-theme=dark\]\{[^}]*--row-hover:#262624' "$prev"
for f in "$idx" "$prev"; do
  n=$(basename "$f")
  chk "$n: --line-soft は accent 6%" '--line-soft:color-mix\(in srgb,var\(--accent\) 6%,transparent\)' "$f"
  chk "$n: ページ Light #f5f5f4 / カード Light #ffffff を維持" '--bone:#f5f5f4;--mute:#6b6b6e;--surface:#ffffff;' "$f"
  chk "$n: ページ Dark #141413（ソリッド）・--page #0e0e0e・--mute #8b8b8e・カード Dark #1c1c1a（#100）" '--bone:#141413;--page:#0e0e0e;--mute:#8b8b8e;--surface:#1c1c1a;--surface-sel:#2a2a2a;--row-hover:#262624;' "$f"
done
chk 'tokens-preview: --r-card 16px / --r-pill 999px' '--r-card:16px;--r-pill:999px' "$prev"

# (3) 規定の中身（Issue #20 の決めごと）
inau '1px の枠線を使わない（カード・表・サブナビ・バナー）' 'カード・表・サブナビ・バナーに <strong>1px の枠線を使わない'
inau 'Light の面: #f5f5f4 → #ffffff → #ebebea'               '#f5f5f4.*#ffffff.*#ebebea'
inau 'Dark の面: ページ #141413（背景の地は --page #0e0e0e）→ カード #1c1c1a → 選択 #2a2a2a（#100）' '#141413.*#1c1c1a.*#2a2a2a'
inau '表の行の区切りは ink / bone 6%（--accent の 6%）'          '<code>--line-soft</code>（<code>--accent</code> の 6%。Light は ink、Dark は bone'
inau '例外: 入力欄・:focus-visible・danger 40%'               '入力欄.*focus-visible.*危険（danger）の枠 40%'
inau '文字 5 段: ページタイトル 22 / 600 / 行高 1.35 / 字間 .01em / --app-title' '<td>ページタイトル</td><td>22px / 600</td><td>1\.35</td><td>\.01em</td><td><code>--app-title</code>'
inau '文字 5 段: 節・カードの題 16 / 600 / 1.5 / .01em / --app-section'         '<td>節・カードの題</td><td>16px / 600</td><td>1\.5</td><td>\.01em</td><td><code>--app-section</code>'
inau '文字 5 段: 項目名・ナビ・ボタン 15 / 600 / 1.5 / .01em（ナビ・ボタンは 0）/ --app-item' '<td>項目名・ナビ・ボタン</td><td>15px / 600</td><td>1\.5</td><td>\.01em（ナビ・ボタンは 0）</td><td><code>--app-item</code>'
inau '文字 5 段: 本文 14 / 400 / 1.7 / .02em / --app-body'                       '<td>本文</td><td>14px / 400</td><td>1\.7</td><td>\.02em</td><td><code>--app-body</code>'
inau '文字 5 段: 説明・チップ・表の見出し 13 / 400 mute / 1.6 / .02em / --app-desc' '<td>説明・チップ・表の見出し</td><td>13px / 400</td><td>1\.6</td><td>\.02em</td><td><code>--app-desc</code></td><td><code>--mute</code>'
inau '表のセルの中身は本文の段（14 / 400・セルの行高だけ 1.5）・項目名 15 / 600・表の見出し 13 / 400 mute' '表のセルの中身は本文の段（14 / 400、セルの行高だけ 1\.5）.*項目名の段（15 / 600）、表の見出しは 13 / 400 mute'
insec '文字の節: 表のセルの中身は本文の段・項目名 15 / 600・表の見出し 13 / 400 mute' typography '表のセルの中身は本文の段（14 / 400。セルの行高だけ 1\.5）.*項目名の段（15 / 600）、表の見出しは 13 / 400 mute'
nottext '#app-ui の表に 700 の段がない'                        "$au" '<td>[0-9]+px / 700</td>'
inau 'アプリ画面のウェイトは最大 600・700 は使わない'          'アプリ画面のウェイトは最大 600。700 は使わない'
insec 'ウェイト: Bold (700) は「アプリ画面は最大 600、700 は使わない」' typography 'Bold \(700\)</strong>: <a href="#app-ui">アプリ画面</a>は最大 600、700 は使わない'
notinsec 'ウェイト: 「700 はアプリのページタイトルだけ」が残っていない' typography '700 はアプリのページタイトルだけ|ページタイトル（28px）だけ'
inau '12px などの中間サイズは使わない・14px は本文の段'          '12px などの中間サイズは使わない。14px（sm）は本文の段'
inau '見出しタグと表示サイズの節と矛盾しない旨'               '「見出しタグと表示サイズ」とは矛盾しない'
inau 'カード・バナーの余白 20〜24px（標準 22px）'             '20〜24px（標準 22px）'
inau 'カード同士 16px'                                        'カード同士の間</td><td>16px'
inau 'カード・表・バナーの角 16px'                            'カード・表・バナーの角</td><td>16px'
inau 'ボタン・チップ・選んでいるナビはピル 999px'             'ボタン・チップ・選んでいるナビ</td><td>ピル <code>border-radius: 999px'
inau '主なボタンは塗りピル・それ以外は静かなピル'            '主なボタンは <code>--accent</code> の塗りピル.*<code>--surface-sel</code> の静かなピル'
# 既存の「文字」節の記述は消していない
chk '文字節: 見出しタグと表示サイズの独立を維持' '<h3 class="h">見出しタグと表示サイズ</h3>' "$idx"
chk '文字節: スケール xs12〜3xl40 を維持'        'xs 12 / sm 14 / base 16 / lg 18 / xl 24 / 2xl 32 / 3xl 40' "$idx"

# (4) 見本の CSS（枠線を使わない・ピル・16px・文字 5 段）
chk 'カード: 枠線なし・角 --r-card・余白 22px'       '^\.card\{background:var\(--surface\);border-radius:var\(--r-card\);padding:var\(--pad-card,22px\)\}' "$prev"
chk 'カード余白トークン --pad-card は 22px'          '--pad-card:22px' "$prev"
chk '.ui .btn はピル（--r-pill）・15px / 600'          '^\.ui \.btn\{[^}]*border-radius:var\(--r-pill\);font:600 15px' "$prev"
chk '.ui .btn.sm は 14px / 600 にそろえる（通常ボタンは 15）' '\.ui \.btn\.sm\{height:32px;padding:0 14px;font-size:14px\}' "$prev"
chk 'それ以外のボタン .sec は surface-sel のピル'      '\.sec\{background:var\(--surface-sel\);color:var\(--ink\);border-color:transparent\}' "$prev"
chk 'danger の枠 45% を維持'                           '\.ui \.dan\{[^}]*border-color:color-mix\(in srgb,var\(--danger\) 45%' "$prev"
chk 'チップ .pill: 13px / 400・ピル・枠は状態色 40%（外寸を .pill.neu とそろえる padding 2px 11px）' '^\.pill\{[^}]*font-size:13px;font-weight:400;padding:2px 11px;border:1px solid color-mix\(in srgb,var\(--c\) 40%,transparent\);border-radius:var\(--r-pill\);color:var\(--c\);background:color-mix\(in srgb,var\(--c\) 10%,transparent\)' "$prev"
chk '表の区切りは --line-soft'                          '--table-divider:var\(--stroke\) solid var\(--line-soft\)' "$prev"
chk '表の見出しは 13px・本文は 14px'                    '--table-head-size:13px;--table-body-size:14px' "$prev"
chk '表の行ホバーは --row-hover'                        '--table-row-hover:var\(--row-hover\)' "$prev"
chk '#app-ui の見本ブロックの内側の余白は --pad-card'  '#app-ui \.au-fig\{[^}]*padding:var\(--pad-card\)' "$prev"
chk '#app-ui の表は 640px 以下で横に流さない（担当を省く・2 段）' '@media\(max-width:640px\)\{#app-ui \.au-tbl th,#app-ui \.au-tbl td\{[^}]*\}.*\.au-opt\{display:none\}.*\.au-stack tr\{display:grid' "$prev"
chk '#app-ui の表: 担当の列（.au-opt）を th・td に付けた'  'au-opt">担当</th>.*class="au-opt">いろは</td>' "$prev"
chk '#app-ui の「面のトークン」表は .au-stack'            'class="tbl2 au-tbl au-stack" aria-label="面のトークン"' "$prev"
chk '#app-ui の「面のトークン」表の Light / Dark セルに data-label' 'td data-label="Light"><div class="hx" style="margin:0"><button type="button" data-hex="#f5f5f4">' "$prev"
chk '#app-ui の行ホバー中のチップは accent-soft 地（--mute-on-soft は 5.6 / 5.1:1。Light / Dark 実測）' '#app-ui \.au-tbl tbody tr:hover \.au-chip\{background:var\(--accent-soft\)\}' "$prev"
for tg in table tbody; do
  o=$(grep -o "<$tg[ >]" "$prev" | wc -l); c=$(grep -o "</$tg>" "$prev" | wc -l)
  [ "$o" = "$c" ] && ok "tokens-preview: <$tg> と </$tg> の数が合う（$o）" || ng "tokens-preview: <$tg> が $o 個・</$tg> が $c 個で閉じ忘れ"
done
chk 'index: アプリ UI の本文で表・一覧の行のホバーは --row-hover' '表・一覧の行のホバーは <code>--row-hover</code> <code>#f5f5f4</code>' "$idx"
chk 'サブナビ .tabs は選択が surface-sel のピル'        '\.tabs button:hover,\.tabs button\[aria-selected=true\]\{background:var\(--surface-sel\)\}' "$prev"
chk 'サブナビ .tabs はピル・15px / 600'                 '\.tabs button\{[^}]*font:600 15px[^}]*border-radius:var\(--r-pill\)' "$prev"
chk '縦のナビ .nv a はピル・15px / 600'                 '#states \.nv a\{[^}]*border-radius:var\(--r-pill\)[^}]*font-size:15px;font-weight:600' "$prev"
chk 'バナー .bn .in は surface-sel・角 16・枠線なし'     '#states \.bn \.in\{[^}]*border-radius:var\(--r-card\);background:var\(--surface-sel\)' "$prev"
chk '入力欄の枠は残す（.ui .fld。色は --border-field）' '^\.ui \.fld\{[^}]*border:1px solid var\(--border-field\)' "$prev"
chk ':focus-visible の --focus の輪は残す'              '^:focus-visible\{outline:2px solid var\(--focus\)' "$prev"
# 状態の見分け（背景色だけで示す部品が --surface-sel と同色にならない）
chk '.sec のホバーは surface-sel に ink 8% を重ねる'        '\.sec:hover\{background:color-mix\(in srgb,var\(--ink\) 8%,var\(--surface-sel\)\)\}' "$prev"
chk '押下トグル .tgl: 未押下は透明・押下は accent-soft'     '#states \.btn\.sec\.tgl\{background:transparent\}.*#states \.btn\.sec\.tgl\[aria-pressed=true\]\{background:var\(--accent-soft\)' "$prev"
chk 'フィルタチップ .fchip の選択は .on で --accent の塗り（aria-pressed は付けない）' '#p2 \.fchip\.on\{background:var\(--accent\);color:var\(--bone\)\}' "$prev"
chk '選択中の縦ナビ .acct.on は surface-sel'  '#states \.nv a\.acct\.on\{background:var\(--surface-sel\)\}' "$prev"
chk '選択中の行 .rw.on は surface-sel'  '#states \.rw\.on\{background:var\(--surface-sel\)\}' "$prev"
chk 'forced-colors: サブナビ・ナビの選択は Highlight、タブは下線が Highlight' 'forced-colors:active\)\{\.tabs button\[aria-selected=true\],#states \.nv a\.acct\.on\{background:Highlight[^}]*\}#states \.tb40 button\[aria-selected=true\]\{border-bottom-color:Highlight' "$prev"
chk 'ペイン .pn・.ld・.rowsel は枠なしの surface-sel'         '#states \.pn>\*\{min-width:0;border-radius:var\(--r-card\);background:var\(--surface-sel\)' "$prev"
# #app-ui の見本: 文字は 22 / 16 / 15 / 14 / 13 の 5 段だけ・ウェイトは最大 600・枠線なし
inpv '#app-ui の見本: 段のトークン --app-title 22 / --app-section 16 / --app-item 15 / --app-body 14 / --app-desc 13' '#app-ui\{--app-title:22px;--app-section:16px;--app-item:15px;--app-body:14px;--app-desc:13px\}'
inpv '#app-ui の見本: .au-t1 は 22 / 600 / 1.35 / .01em'            '\.au-t1\{font-size:var\(--app-title\);font-weight:600;line-height:1\.35;letter-spacing:\.01em\}'
inpv '#app-ui の見本: .au-title は 22 / 600 / 1.35 / .01em'         '\.au-title\{margin:0;font-size:var\(--app-title\);font-weight:600;line-height:1\.35;letter-spacing:\.01em\}'
inpv '#app-ui の見本: 節 16 / 600 / 1.5 / .01em（.au-t2）'          '\.au-t2\{font-size:var\(--app-section\);font-weight:600;line-height:1\.5;letter-spacing:\.01em\}'
inpv '#app-ui の見本: 節・カードの題 .au-sec は 16 / 600 / 1.5 / .01em' '\.au-sec\{margin:0;font-size:var\(--app-section\);font-weight:600;line-height:1\.5;letter-spacing:\.01em\}'
inpv '#app-ui の見本: 項目名 15 / 600 / 1.5 / .01em（.au-t3）'      '\.au-t3\{font-size:var\(--app-item\);font-weight:600;line-height:1\.5;letter-spacing:\.01em\}'
inpv '#app-ui の見本: ナビは 15 / 600・字間 0'                       '\.au-nav a\{[^}]*font-size:var\(--app-item\);font-weight:600;letter-spacing:0'
inpv '#app-ui の見本: 本文 14 / 400 / 1.7 / .02em（.au-t4）'        '\.au-t4\{font-size:var\(--app-body\);font-weight:400;line-height:1\.7;letter-spacing:\.02em\}'
inpv '#app-ui の見本: 本文の段をバナーに使う（14 / 1.7 / .02em）'    '\.au-banner\{[^}]*font-size:var\(--app-body\);line-height:1\.7;letter-spacing:\.02em'
inpv '#app-ui の見本: 説明 13 / 400 / 1.6 / .02em（.au-t5）'        '\.au-t5\{font-size:var\(--app-desc\);font-weight:400;line-height:1\.6;letter-spacing:\.02em;color:var\(--mute\)\}'
inpv '#app-ui の見本: .au-desc は 13 / 400 / 1.6 / .02em'           '\.au-desc\{[^}]*font-size:var\(--app-desc\);font-weight:400;line-height:1\.6;letter-spacing:\.02em'
inpv '#app-ui の見本: 表のセル td は本文 14（--app-body）・行高 1.5'   '\.au-tbl td\{font-size:var\(--app-body\);line-height:1\.5\}'
inpv '#app-ui の見本: 行の先頭の項目名 .au-it は 15 / 600（--app-item）' '\.au-tbl \.au-it\{font-size:var\(--app-item\);font-weight:600\}'
inpv '#app-ui の見本: ボタンの字間は 0'                          '#app-ui \.btn\{letter-spacing:0\}'
nottext '#app-ui の見本の CSS に font-weight:700 がない' "$pv" 'font-weight:700'
if printf '%s' "$pv" | awk '/<style>/{f=1} f{print}' | grep -Ev '\.au-(glass|soft|opq)' | grep -Eq 'border:1px solid|border-bottom:1px solid var\(--border\)'; then ng '#app-ui の見本の CSS に 1px solid の枠線がある（区切りの --line-soft は可。ガラス .au-glass・ソフトガラス .au-soft・不透明のポップオーバー .au-opq は枠を持つ見本なので除く）'; else ok '#app-ui の見本の CSS に 1px solid の枠線がない（.au-glass・.au-soft・.au-opq を除く）'; fi
sizes=$(printf '%s' "$pv" | awk '/<style>/{f=1} f&&/<\/style>/{exit} f{print}' | grep -o 'font-size:[0-9.]*px' | sort -u | tr '\n' ' ')
case "$sizes" in *"font-size:12px"*|*"font-size:28px"*) ng "#app-ui の見本に旧サイズ（12 / 28）がある: $sizes";; *) ok "#app-ui の見本の px 直指定に 12 / 28 がない（段は --app-* で 22 / 16 / 15 / 14 / 13）: $sizes";; esac
# 使い分け表 .ut は index.html と同じ: 行の区切りは --line-soft（--border は表に使わない）・th は 400 / 13px / --mute（#86）
ut=$(grep -E '^\.ut\{' "$prev")
[ -n "$ut" ] && ok 'tokens-preview: .ut の定義がある' || ng 'tokens-preview: .ut の定義がない'
nottext 'tokens-preview: .ut に var(--border) を使わない（表の区切りは --line-soft）' "$ut" 'var\(--border\)'
intext  'tokens-preview: .ut の行の区切りは 1px の --line-soft'  "$ut" '\.ut th,\.ut td\{[^}]*border-bottom:1px solid var\(--line-soft\)'
intext  'tokens-preview: .ut の th は 400 / 13px / --mute'        "$ut" '\.ut th\{font-weight:400;font-size:13px;color:var\(--mute\)\}'

# (5) いろはの決定（#21 の直し）: 浮かぶ面は --line-soft の枠・アラートは帯なし・線でなく余白・図の点線なし
inau '浮かぶ面は 1px の枠を残す・色は --line-soft・影は今のまま'  '浮かぶ面は、<strong>1px の枠を残す</strong>。色は <code>--line-soft</code>（ink 6%、Dark は bone 6%）、影は今のまま'
inau 'アラート: 地 surface-sel・角 16px・左の帯なし・状態色はアイコンか丸だけ・danger だけ枠 40%' 'インラインアラートの地は <code>--surface-sel</code>、角は 16px.*左の状態色の帯は使わない</strong>。状態色は先頭のアイコンか丸だけ.*danger のアラートだけは枠 40%'
inau '題の下・グループの上に線を引かない・項目 16px・まとまり 24px'  'カードの題の下やフォームのグループの上に線を引かない。区切りは余白で出す: 項目のあいだは 16px、まとまりのあいだは 24px。線にするより、面の濃さの差を優先する'
notchk 'アラートの状態色の帯を「規定の対象外」にしていない'          '状態色の帯は、この規定の対象外|アラートの角は、この規定の対象外' "$idx"
# 浮かぶ面（モーダル・ダイアログ・ドロップダウン・ポップオーバー）の枠は 1px の --line-soft。--border の枠は残さない
for sel in '\.modal' '\.sheet' '#states \.zs \.dd1' '#states \.zs \.mdl' '#states \.zs \.pop' '#states \.dlg' '#states \.dpn' '#p0 \.dd-panel' '#p0 \.pop' '#p1 \.sugg' '#p2 \.cmdk' '#p2 \.coach-tip' '#p2 \.snackbar'; do
  chk "浮かぶ面 $sel: 1px の --line-soft の枠" "^$sel\{[^}]*border:1px solid var\(--line-soft\)" "$prev"
  notchk "浮かぶ面 $sel: --border の枠を残していない" "^$sel\{[^}]*border:1px solid var\(--border\)" "$prev"
done
chk 'モーダルの影は今のまま（--shadow-modal）'                '^\.modal\{[^}]*box-shadow:var\(--shadow-modal\)' "$prev"
chk '--shadow-modal の値は変えない（Light）'                  '\[data-theme=light\]\{--shadow-modal:0 1px 2px rgba\(0,0,0,\.06\)\}' "$prev"
chk '--shadow-modal の値は変えない（Dark）'                   '\[data-theme=dark\]\{--shadow-modal:0 1px 2px rgba\(0,0,0,\.4\)\}' "$prev"
# アラート .al: 左の帯なし・surface-sel・角 16px・danger だけ枠 40%・状態色はアイコンだけ
chk 'アラート .al: surface-sel・角 --r-card・左の帯なし'      '^\.al\{[^}]*border:1px solid transparent;border-radius:var\(--r-card\);background:var\(--surface-sel\)' "$prev"
notchk 'アラート .al に border-left がない'                   '^\.al\{[^}]*border-left' "$prev"
chk 'アラートの状態色は先頭のアイコンだけ'                    '\.al>span:first-child\{color:var\(--c,var\(--info\)\)\}' "$prev"
chk 'danger のアラートだけ枠 40%'                             '\.al\.al-dan\{border-color:color-mix\(in srgb,var\(--danger\) 40%,transparent\)\}' "$prev"
n=$(grep -c 'class="al al-dan ' "$prev"); [ "$n" -eq 1 ] && ok 'al-dan は danger のアラート 1 つだけ' || ng "al-dan の数が違う: $n"
# 線でなく余白: .np-card の題の下線・.np-fs の上線をなくし、項目 16 / まとまり 24
chk '.np-card-t: 下線なし・上と左右 24'                       '#states \.np-card-t\{margin:0;padding:var\(--s-6\) var\(--s-6\) 0;' "$prev"
notchk '.np-card-t に border がない'                          '#states \.np-card-t\{[^}]*border' "$prev"
chk '.np-fs: 上線なし・項目のあいだ 16（--gap-field）'        '#states \.np-fs\{margin:0;min-width:0;padding:0;border:0;display:flex;flex-direction:column;gap:var\(--gap-field\)\}' "$prev"
notchk '.np-fs に border-top がない'                          '#states \.np-fs\{[^}]*border-top' "$prev"
chk '.np-form: まとまりのあいだ 24（--s-6）'                  '#states \.np-form\{[^}]*gap:var\(--s-6\)\}' "$prev"
# 「面は濃さで分ける」の図: 点線の枠をなくし、濃さの差だけで見せる
notchk '#app-ui の図 .au-fig に点線・破線の枠がない'           '\.au-fig\{[^}]*(outline|border)[^}]*(dashed|dotted)' "$prev"
notchk '#app-ui の節に点線・破線がない'                       'dashed|dotted' <(printf '%s' "$pv")
# フォローアップ（PR #78）: タブ・disabled の opacity・ドロワー・バッジ・ウェイトの決まり
chk 'タブ .tb40: 下線 2px・角なし・非選択 --mute・左右 --s-3'   '#states \.tb40 button\{height:40px;padding:0 var\(--s-3\);background:none;border:0;border-bottom:2px solid transparent;border-radius:0;color:var\(--mute\)' "$prev"
chk 'タブ .tb40: 選択は --accent の下線（地は塗らない）'         '#states \.tb40 button\[aria-selected=true\]\{color:var\(--ink\);border-bottom-color:var\(--accent\)\}' "$prev"
chk '入力欄 .fld:disabled も opacity .4'                       '^\.ui \.fld:disabled\{opacity:\.4;' "$prev"
notchk 'disabled に opacity .5 を使わない'                      'disabled[^{]*\{[^}]*opacity:\.5[^0-9]' "$prev"
chk 'モバイルドロワーの項目はピル（--r-pill）'                  '#p0 \.mnav-panel a\{[^}]*border-radius:var\(--r-pill\)' "$prev"
chk '#toast の font に sans-serif の予備がある'                 '^#toast\{[^}]*font:400 14px Sora,"Noto Sans JP",sans-serif' "$prev"
chk '#toast の font に sans-serif の予備がある（index）'        '^#toast\{[^}]*font:400 14px Sora,"Noto Sans JP",sans-serif' "$idx"
chk '#states の決まりに「入力欄も .4」'                         '入力欄も <code>\.4</code>' "$idx"
chk '決まりに「バッジの数字は 11px Mono・最小 18」'              'バッジの数字は 11px Mono・最小 18' "$idx"
chk '見出しのウェイトは最大 600'                                '見出しのウェイトは最大 600' "$idx"
nottext '「提案」が色の節に残っていない'                        "$(cat "$idx")" '（提案）|提案値'
chk '--r-lg のラベルはポップオーバー・ドロップ領域'             '--r-lg</code><br><span class="tk">12px · ポップオーバー・ドロップ領域など' "$prev"

# (6) #100: ダークのページ背景はインク #0e0e0e に光・フェード・粒（動きなし）・ガラスは浮かぶ面だけ・一覧と表は不透明・ライトは変えない
# 規定の CSS の値（Issue #100 の指定どおり）
# ダークの地: --page は #0e0e0e（インク）。右上・左下の光、上下のフェード、粒の 5 枚を重ねる（Issue #100 の指定どおり）
au1=$(printf '%s' "$au" | tr '\n' ' ')
pv1=$(printf '%s' "$pv" | tr '\n' ' ')
grain='data:image/svg\+xml,%3Csvg xmlns=.http://www\.w3\.org/2000/svg. width=.160. height=.160.%3E%3Cfilter id=.n.%3E%3CfeTurbulence type=.fractalNoise. baseFrequency=.0\.9. numOctaves=.2. stitchTiles=.stitch.[^"]*feColorMatrix values=.0 0 0 0 1  0 0 0 0 1  0 0 0 0 1  0 0 0 0\.7 0.[^"]*"'
for f in "$idx" "$prev"; do
  n=$(basename "$f")
  chk "$n: Dark の --page はインク #0e0e0e（斜めグラデにしない）" '^\[data-theme=dark\]\{[^}]*--page:#0e0e0e;' "$f"
  notchk "$n: --page に linear-gradient を使わない" '--page:linear-gradient' "$f"
  chk "$n: 地の枠 .pgbg は absolute・inset 0・pointer-events:none・z-index:0・インクのフォールバックは #0e0e0e" '^\.pgbg\{position:absolute;inset:0;overflow:hidden;isolation:isolate;pointer-events:none;z-index:0;background:var\(--page,#0e0e0e\)\}$' "$f"
  chk "$n: 地の各層は absolute・pointer-events:none" '^\.pgbg>div\{position:absolute;pointer-events:none\}$' "$f"
  chk "$n: 右上の光 top -33% right -25% 120vh blur 64px opacity .18 radial-gradient(.45 / 60%)" '^\.pgbg-tr\{top:-33%;right:-25%;width:120vh;height:120vh;border-radius:50%;filter:blur\(64px\);opacity:\.18;background:radial-gradient\(circle at center,rgba\(245,245,244,\.45\),transparent 60%\)\}$' "$f"
  chk "$n: 左下の光 bottom -33% left -25% 100vh blur 64px opacity .10 radial-gradient(.4 / 65%)" '^\.pgbg-bl\{bottom:-33%;left:-25%;width:100vh;height:100vh;border-radius:50%;filter:blur\(64px\);opacity:\.10;background:radial-gradient\(circle at center,rgba\(245,245,244,\.4\),transparent 65%\)\}$' "$f"
  chk "$n: 上のフェード left 0 right 0 top 0 高さ 40px rgba(14,14,14,.85) → transparent" '^\.pgbg-ft\{left:0;right:0;top:0;height:40px;background:linear-gradient\(to bottom,rgba\(14,14,14,\.85\),transparent\)\}$' "$f"
  chk "$n: 下のフェード left 0 right 0 bottom 0 高さ 48px rgba(14,14,14,.9) → transparent" '^\.pgbg-fb\{left:0;right:0;bottom:0;height:48px;background:linear-gradient\(to top,rgba\(14,14,14,\.9\),transparent\)\}$' "$f"
  chk "$n: 粒 inset 0・overlay・opacity .13・fractalNoise 0.9 / 2 / stitch・feColorMatrix（alpha 0.7）" "^\.pgbg-gr\{inset:0;mix-blend-mode:overlay;opacity:\.13;background-image:url\(\"$grain\);background-size:160px 160px\}\$" "$f"
  chk "$n: 実ページの地は fixed・z-index:0・Dark だけ表示（内容より下・body の背景より上。-1 にしない）" '^body>\.pgbg\{position:fixed;z-index:0;display:none\}html\[data-theme=dark\] body>\.pgbg\{display:block\}html\[data-theme=dark\] body\{position:relative;isolation:isolate\}html\[data-theme=dark\] body>\.(wrap|w)\{position:relative;z-index:1\}$' "$f"
  notchk "$n: 実ページの地の z-index に -1・calc(var(--z-base) - 1) を使わない（body の背景の裏に隠れて光が消える）" '^body>\.pgbg\{[^}]*z-index:(-|calc)' "$f"
  chk "$n: Dark の body は background-attachment:fixed のまま" 'html\[data-theme=dark\] body\{background-attachment:fixed\}' "$f"
  chk "$n: <body> の直後に 5 層の地を置く" '<body><div class="pgbg" aria-hidden="true"><div class="pgbg-tr"></div><div class="pgbg-bl"></div><div class="pgbg-ft"></div><div class="pgbg-fb"></div><div class="pgbg-gr"></div></div>' "$f"
  notchk "$n: 地に animation・transition・@keyframes（drift・flicker）を付けない" '^\.pgbg[^{]*\{[^}]*(animation|transition)|@keyframes (drift|flicker|pgbg)' "$f"
  notchk "$n: 地のインクに #000・#000000・#050505 を使わない" '^\.pgbg[^{]*\{[^}]*#(000000|000|050505)\b' "$f"
  notchk "$n: 地に格子・点・しま（repeating-・conic-gradient）を使わない" '^\.pgbg[^{]*\{[^}]*(repeating-(linear|radial)-gradient|conic-gradient)' "$f"
  notchk "$n: 地の層に backdrop-filter を付けない" '^\.pgbg[^{]*\{[^}]*backdrop-filter' "$f"
done
nl=$(grep -o 'class="pgbg-[a-z]*"' "$idx" | wc -l | tr -d ' ')
[ "$nl" = 5 ] && ok 'index: 地の層は 5 つだけ（光 2・フェード 2・粒 1。輪や格子の層を足さない）' || ng "index: 地の層の数が違う: $nl"
nl=$(grep -o 'class="pgbg-[a-z]*"' "$prev" | wc -l | tr -d ' ')
[ "$nl" = 20 ] && ok 'tokens-preview: 地の層は 4 組（実ページ・地だけの面・窓 2 枚）の 5 層ずつ' || ng "tokens-preview: 地の層の数が違う: $nl"
for f in "$idx" "$prev"; do
  n=$(basename "$f")
  chk "$n: body の背景は var(--page,var(--bone))（Light は --page が無く --bone の 1 色のまま）" 'body\{margin:0;background:var\(--page,var\(--bone\)\)' "$f"
  notchk "$n: Light（:root）に --page を定義していない（ライトは変えない）" '^:root[^{]*\{[^}]*--page:' "$f"
  chk "$n: Light の値はそのまま（--bone #f5f5f4・--surface #ffffff・--surface-sel #ebebea・--row-hover #f5f5f4・--mute #6b6b6e）" '^:root[^{]*\{[^}]*--bone:#f5f5f4;--mute:#6b6b6e;--surface:#ffffff;--surface-sel:#ebebea;--row-hover:#f5f5f4;' "$f"
done
inau '#app-ui に「4. ダークのページ背景とガラス」の節がある' '<h3>4\. ダークのページ背景とガラス</h3>'
inau '規定: 地は --page #0e0e0e のインクの上に 5 枚（動きなし・pointer-events:none・コンテンツより下）' '--page = #0e0e0e のインクの上に 5 枚を重ねる（動きなし。pointer-events: none。z-index はコンテンツより下）'
intext '規定: 右上の光' "$au1" 'position: absolute; top: -33%; right: -25%; width: 120vh; height: 120vh;.*border-radius: 50%; filter: blur\(64px\); opacity: \.18;.*radial-gradient\(circle at center, rgba\(245, 245, 244, \.45\), transparent 60%\);'
intext '規定: 左下の光' "$au1" 'position: absolute; bottom: -33%; left: -25%; width: 100vh; height: 100vh;.*border-radius: 50%; filter: blur\(64px\); opacity: \.10;.*radial-gradient\(circle at center, rgba\(245, 245, 244, \.4\), transparent 65%\);'
intext '規定: 上のフェード' "$au1" 'top: 0; height: 40px;.*linear-gradient\(to bottom, rgba\(14, 14, 14, \.85\), transparent\);'
intext '規定: 下のフェード' "$au1" 'bottom: 0; height: 48px;.*linear-gradient\(to top, rgba\(14, 14, 14, \.9\), transparent\);'
inau '規定: 粒' 'position: absolute; inset: 0; mix-blend-mode: overlay; opacity: \.13;'
inau '規定: 粒は fractalNoise baseFrequency 0.9 numOctaves 2 stitchTiles stitch・feColorMatrix' 'feTurbulence fractalNoise baseFrequency 0\.9 numOctaves 2 stitchTiles stitch.*feColorMatrix 0 0 0 0 1 / 0 0 0 0 1 / 0 0 0 0 1 / 0 0 0 0\.7 0'
nottext '#app-ui（index）: 斜めグラデ・#050505 の 1 色を地にしない' "$au" 'background: linear-gradient\(165deg|--page: ?linear-gradient'
intext '見本: 地の規定の CSS（光・フェード・粒）' "$pv1" '/\* 右上の光 \*/.*/\* 左下の光 \*/.*/\* 上のフェード \*/.*/\* 下のフェード \*/.*/\* 粒'
inau '規定: ガラスの background' 'background: rgba\(20, 20, 18, 0\.42\);'
inau '規定: ガラスの backdrop-filter' 'backdrop-filter: blur\(28px\) saturate\(1\.7\);'
inau '規定: ガラスの -webkit-backdrop-filter' '-webkit-backdrop-filter: blur\(28px\) saturate\(1\.7\);'
inau '規定: ガラスの border' 'border: 1px solid rgba\(255, 255, 255, 0\.18\);'
inau '規定: ガラスの box-shadow は inset 0 1px 0 の 1 行' 'box-shadow: inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\);'
inpv '見本: ガラスの box-shadow は inset 0 1px 0 の 1 行' 'box-shadow: inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\);'
# box-shadow に ind を入れない（inset の打ち間違い）
nottext 'index: box-shadow に ind を入れない（inset が正）' "$au" 'box-shadow:[^;]*\bind\b'
nottext 'tokens-preview: box-shadow に ind を入れない（inset が正）' "$pv" 'box-shadow:[^;]*\bind\b'
inau '規定: ガラスは浮いているものだけ（ナビ・上のバー・ポップオーバー・モーダル・トースト・フローティングツールバー）' 'ナビ、上のバー、ポップオーバー、モーダル、<strong>トースト</strong>、フローティングツールバー'
inau '規定: 一覧・カード・パネルはソフトガラス・文字が詰まった面だけ不透明（--surface #1c1c1a・--row-hover #262624）' '一覧・カード・設定のパネルなど普通の内容の面は、ソフトガラス.*行のホバー <code>--row-hover</code> <code>#262624</code>.*文字が詰まった面は不透明のまま（<code>--surface</code> <code>#1c1c1a</code>'
inau '規定: backdrop-filter がない環境は不透明の --surface' '<code>backdrop-filter</code> がない環境では、ガラスを不透明の <code>--surface</code>（Dark <code>#1c1c1a</code>）に落とす。Dark のトーストも同じ'
inau '規定: ソリッドが要るところは #141413' 'ソリッドの値が要るところ.*<code>#141413</code>'
inau '規定: 屈折・緑がかった暗さ・写真の全体背景をしない' 'Apple Liquid Glass.*屈折.*緑がかった暗さ.*写真を全体の背景'
chk 'ガラス .au-glass: Issue の 5 つの値（角丸は --r-card のまま）' '^#app-ui \.au-glass\{background:rgba\(20, 20, 18, 0\.42\);-webkit-backdrop-filter:blur\(28px\) saturate\(1\.7\);backdrop-filter:blur\(28px\) saturate\(1\.7\);border:1px solid rgba\(255, 255, 255, 0\.18\);box-shadow:inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\)\}' "$prev"
chk 'ガラスのフォールバック: backdrop-filter がなければ不透明の --surface に縁とハイライト（#102）' '@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{#app-ui \.au-glass\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}\}' "$prev"
chk 'フォールバックの見本 .au-nofx は不透明の --surface・縁とハイライト・backdrop-filter なし（#102）' '#app-ui \.au-glass\.au-nofx\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\);-webkit-backdrop-filter:none;backdrop-filter:none\}' "$prev"
# ガラスの数えは #app-ui の見本（$pv）の中だけ。ファイル全体の au-glass は数えない（他の節の .modal などと混ざらないように）
ng6=$(printf '%s' "$pv" | grep -o 'class="au-\(nav\|top\|pop\|toast\)-g au-glass' | wc -l | tr -d ' ')
na=$(printf '%s' "$pv" | grep -o 'class="[^"]*au-glass' | wc -l | tr -d ' ')
[ "$ng6" = 8 ] && [ "$na" = 8 ] && ok 'ガラスはナビ・上のバー・ポップオーバー・トーストの 4 面だけ（#app-ui の見本の中で、ガラスあり・フォールバックの 2 枚で計 8）' || ng "ガラスの付く面が 4 面×2 枚でない（#app-ui の nav/top/pop/toast: $ng6・#app-ui 全体: $na）"
chk 'Dark のトースト #toast はガラス（index・tokens-preview）。Light の #toast は ink の塗りのまま' '^\[data-theme=dark\] #toast\{background:rgba\(20, 20, 18, 0\.42\);color:var\(--ink\);-webkit-backdrop-filter:blur\(28px\) saturate\(1\.7\);backdrop-filter:blur\(28px\) saturate\(1\.7\);border:1px solid rgba\(255, 255, 255, 0\.18\);box-shadow:inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\)\}' "$idx"
chk 'Dark のトーストのフォールバック: backdrop-filter がなければ不透明の --surface に縁とハイライト（index・#102）' '^@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{\[data-theme=dark\] #toast\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}\}' "$idx"
chk 'Dark のトーストはガラス・フォールバックは不透明の --surface に縁とハイライト（tokens-preview・#102）' '\[data-theme=dark\] #toast\{background:rgba\(20, 20, 18, 0\.42\);[^}]*backdrop-filter:blur\(28px\) saturate\(1\.7\)[^}]*\}@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{\[data-theme=dark\] #toast\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}\}' "$prev"
chk 'Light の #toast は ink の塗り・bone の文字のまま（index）' '^#toast\{[^}]*background:var\(--ink\);color:var\(--bone\)' "$idx"
notchk 'Light 側にトーストのガラスを足していない（[data-theme=light] #toast）' '\[data-theme=light\] #toast' "$idx"
# ガイド直し 3 件: (1) 静止見本 .tst・.tst.zst も Dark はガラス (2) 下が写真・映像・白い資料になりうる浮かぶガラスは不透明の --surface (3) 中立ピル .pill.neu
chk 'トーストの見た目の文: Light は ink 地に bone 文字・Dark はガラス（#app-ui の 4・backdrop-filter がなければ不透明の --surface #1c1c1a に --ink 字）' '見た目：高さ 40 / ピル / Light は ink 地に bone 文字。Dark はガラス（<a href="#app-ui-glass">#app-ui の 4</a>。<code>backdrop-filter</code> がなければ不透明の <code>--surface</code> <code>#1c1c1a</code> に <code>--ink</code> 字）' "$prev"
chk 'Dark の静止見本 .tst（.tst.zst を含む）は #toast と同じガラス・フォールバックは不透明の --surface に縁とハイライト' '^\[data-theme=dark\] \.tst\{background:rgba\(20, 20, 18, 0\.42\);-webkit-backdrop-filter:blur\(28px\) saturate\(1\.7\);backdrop-filter:blur\(28px\) saturate\(1\.7\);border:1px solid rgba\(255, 255, 255, 0\.18\);box-shadow:inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\);color:var\(--ink\)\}@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{\[data-theme=dark\] \.tst\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}\}' "$prev"
notchk 'Light の .tst は ink の塗り・bone の文字のまま（[data-theme=light] .tst を足していない）' '\[data-theme=light\] \.tst' "$prev"
glassrule='浮かぶガラス（ポップオーバー・トースト・上のバー・ナビ・フローティングツールバー）の下が写真・映像・白い資料になりうる画面では、その部品を不透明の <code>--surface</code> <code>#1c1c1a</code>（縁 <code>--surface-border</code>・ハイライト <code>--surface-highlight</code>）にする。白い内容の上のモーダルと同じ扱い。ガラスの濃さを上げる・縁取りを足す・スクリムを敷く、はしない'
inau '規定: 下が写真・映像・白い資料になりうる浮かぶガラスは不透明の --surface（濃さを上げる・縁取り・スクリムは不可）' "$glassrule"
chk '見本の規定: 下が写真・映像・白い資料になりうる浮かぶガラスは不透明の --surface（濃さを上げる・縁取り・スクリムは不可）' "$glassrule" "$prev"
inau '規定: 白い下地の上の浮かぶガラスでは --ink 2.74:1（7:1 に届かず、不透明の --surface にする）' '白い下地の上の浮かぶガラス.*<code>--ink</code> が 2\.74:1 しか出ず.*不透明の <code>--surface</code> にする'
chk '見本の表: 白い下地の上の浮かぶガラスでは --ink 2.74:1・不透明の --surface #1c1c1a にすると 17.07:1' '白い下地の上の浮かぶガラス（<code>--ink</code> の文字）.*2\.74:1.*data-cr="#ffffff #1c1c1a">17\.07:1' "$prev"
nwp=$(printf '%s' "$pv" | grep -o 'class="au-pop-g au-opq"' | wc -l | tr -d ' ')
[ "$nwp" = 1 ] && ok '白い下地の上のポップオーバーの見本（不透明の --surface 版 .au-opq）が 1 つある' || ng "白い下地の上のポップオーバーの見本が 1 つでない（$nwp）"
notchk '白い下地の上のポップオーバーの見本はガラス（au-glass・backdrop-filter）にしない' 'class="au-pop-g au-opq[^"]*au-glass|\.au-opq[^{]*\{[^}]*backdrop-filter:blur' "$prev"
chk '不透明のポップオーバー .au-opq: --surface・縁 --surface-border・ハイライト --surface-highlight・--shadow-modal' '^#app-ui \.au-opq\{background:var\(--surface\);border:1px solid var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}' "$prev"
nepill='中立（下書き・未導入など状態色を持たない）のステータスピルは、地 <code>--surface-sel</code>・文字 <code>--mute-on-soft</code>・<code>--r-full</code>・縁なし'
chk '規定: 中立のステータスピルは 地 --surface-sel・文字 --mute-on-soft・--r-full・縁なし。状態色のピルとは別の形（index）' "$nepill.*状態色のピル（文字 <code>var\(--状態\)</code>・枠 40%・地 10%）とは別の形" "$idx"
chk '見本の規定: 中立のステータスピル（見本 .pill.neu）は状態色のピルとは別の形（tokens-preview）' "$nepill（見本 <code>\.pill\.neu</code>）。状態色のピル（文字 <code>var\(--状態\)</code>・枠 40%・地 10%）とは別の形" "$prev"
chk '.pill.neu は 地 --surface-sel・文字 --mute-on-soft・--r-full・border なし' '^\.pill\.neu\{background:var\(--surface-sel\);color:var\(--mute-on-soft\);border:0;padding:3px 12px;border-radius:var\(--r-full\)\}' "$prev"
chk '見本: 中立のピル <span class="pill neu"> がある' '<span class="pill neu">' "$prev"
notchk '見本: 状態色を持たない中立ピルを .pill.neu 以外（--c:var(--mute)）で作っていない' 'class="pill" style="--c:var\(--mute\)"' "$prev"
chk '見本: 通知バッジの節の中立ピル「下書き · 2」は .pill.neu' '<span class="pill neu">下書き · 2</span>' "$prev"
chk '--mute-on-soft の値は変えない（color-mix(in srgb, var(--mute) 85%, var(--ink))）' '--mute-on-soft:color-mix\(in srgb,var\(--mute\) 85%,var\(--ink\)\)' "$idx"
notchk '本文の .tbr・.rte-tb はフローティングツールバーではないのでガラスにしない' '(\.tbr|\.rte-tb)[^{]*\{[^}]*backdrop-filter|class="[^"]*(tbr|rte-tb)[^"]*au-glass|class="[^"]*au-glass[^"]*(tbr|rte-tb)' "$prev"
chk 'Dark の .modal 見本: ガラスの 5 行（角丸は --r-xl のまま・Light の .modal には効かない）' '^html\[data-theme=dark\] \.modal:not\(\.shpane\[data-theme=light\] \.modal\),\.shpane\[data-theme=dark\] \.modal\{background:rgba\(20, 20, 18, 0\.42\);backdrop-filter:blur\(28px\) saturate\(1\.7\);-webkit-backdrop-filter:blur\(28px\) saturate\(1\.7\);border:1px solid rgba\(255, 255, 255, 0\.18\);box-shadow:inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\)\}$' "$prev"
chk 'Dark の .modal 見本のフォールバック: backdrop-filter がなければ不透明の --surface に縁とハイライト（#102）' '^@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{html\[data-theme=dark\] \.modal:not\(\.shpane\[data-theme=light\] \.modal\),\.shpane\[data-theme=dark\] \.modal\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}\}$' "$prev"
chk 'Light の .modal は今のまま（--surface・--line-soft の枠・--r-xl・--shadow-modal）' '^\.modal\{width:100%;max-width:420px;background:var\(--surface\);border:1px solid var\(--line-soft\);border-radius:var\(--r-xl\);box-shadow:var\(--shadow-modal\)\}' "$prev"
notchk 'Dark の .modal のガラスに動き（transition・animation）を足していない' '\.modal[^{]*\{[^}]*(transition|animation)' "$prev"
# モーダル影の見本（#st-shadow）: Dark の説明は今のガラスの値にそろえ、Dark の .shpane の後ろにだけ不透明の一覧を置く
chk 'Dark の .shpane の見出しはガラスの影（inset の光 + 0 12px 32px 0.35）で、--shadow-modal の 40% は書かない' '<div class="shpane" data-theme="dark"><p class="st-h">Dark — <code>inset 0 1px 0 rgba\(255, 255, 255, 0\.28\), 0 12px 32px rgba\(0, 0, 0, 0\.35\)</code></p>' "$prev"
notchk 'Dark の .shpane に 40% の見出し・「影はモーダルだけ。」を残さない' '<div class="shpane" data-theme="dark"><p class="st-h">Dark — <code>0 1px 2px|<div class="shpane" data-theme="dark">.*影はモーダルだけ' "$prev"
chk 'Light の .shpane（6%・影はモーダルだけ。）は今のまま' '<div class="shpane" data-theme="light"><p class="st-h">Light — <code>0 1px 2px rgb\(0 0 0 / 6%\)</code></p><div class="scrim"><div class="modal" role="group" aria-label="Light のモーダル見本"><header><span style="font-weight:600">プロジェクトを削除</span></header><div class="bd">影はモーダルだけ。</div>' "$prev"
chk 'Dark の .shpane は、スクリムの前に不透明の一覧 .shback を置く（奥が一覧だとわかる行つき）' '<div class="shpane" data-theme="dark">.*<div class="shbk"><div class="shback" aria-hidden="true"><div class="shrow">.*</div><div class="scrim"><div class="modal"' "$prev"
notchk 'Light の .shpane の後ろには .shback を置かない' '<div class="shpane" data-theme="light">.*(shback|shbk)' "$prev"
chk '.shback は不透明の --surface' '^#states \.shback\{[^}]*background:var\(--surface\)' "$prev"
notchk '.shback・.shrow にガラス（backdrop-filter）・動き（transition・animation）を付けない' '\.(shback|shbk|shrow)[^{]*\{[^}]*(backdrop-filter|transition|animation)' "$prev"
chk 'Dark の影の見本の下の説明は、ガラスにしない面だけが --line-soft の枠で、上の Dark のモーダルはガラスの枠と影と書く' 'ガラスにしない浮かぶ面の分離は 1px の <code>--line-soft</code> の枠が担う（上の Dark のモーダルはガラスの枠と影）' "$prev"
chk '--shadow-modal のカード（#stroke）は Light 6% / Dark 40% を残し、Dark のモーダルはガラス（#app-ui の 4）と書く' '<code>--shadow-modal</code><p class="help">Light 0 1px 2px rgb\(0 0 0 / 6%\) ／ Dark 0 1px 2px rgb\(0 0 0 / 40%\).*アプリ UI の Dark のモーダルはガラスの枠と影（<a href="#app-ui-glass">#app-ui の 4</a>）。<code>--shadow-modal</code> の Dark はガラスじゃない浮かぶ面用' "$prev"
notchk '本文のカード .au-body-g にガラスを付けない（一覧はソフトガラス .au-soft）' 'class="au-body-g[^"]*au-glass' "$prev"
chk '一覧のカード .au-body-g はソフトガラス .au-soft（#102。自分で background を塗らず、不透明の --surface にしない）' '<div class="au-body-g au-soft"><span class="au-tier">ソフトガラス</span><div class="au-h">プロジェクト</div>' "$prev"
notchk '一覧のカード .au-body-g に不透明の --surface を塗らない（普通の内容の面はソフトガラス）' '#app-ui \.au-body-g\{[^}]*background' "$prev"
chk 'ソフトガラス .au-soft: 塗り --surface-soft・blur(20px) saturate(1.4)・縁 --surface-soft-border・ハイライト --surface-soft-highlight（#102）' '^#app-ui \.au-soft\{background:var\(--surface-soft\);-webkit-backdrop-filter:blur\(20px\) saturate\(1\.4\);backdrop-filter:blur\(20px\) saturate\(1\.4\);border:1px solid var\(--surface-soft-border\);box-shadow:inset 0 1px 0 var\(--surface-soft-highlight\)\}$' "$prev"
chk 'ソフトガラスのフォールバック: backdrop-filter がなければ #1c1c1a の --surface に --surface-border と --surface-highlight（#102）' '^@supports not \(\(backdrop-filter:blur\(1px\)\) or \(-webkit-backdrop-filter:blur\(1px\)\)\)\{#app-ui \.au-soft\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\)\}\}$' "$prev"
chk 'フォールバックの見本 .au-soft.au-nofx は不透明の --surface・--surface-border・--surface-highlight・backdrop-filter なし（#102）' '^#app-ui \.au-soft\.au-nofx\{background:var\(--surface\);border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\);-webkit-backdrop-filter:none;backdrop-filter:none\}$' "$prev"
nt1=$(printf '%s' "$pv" | grep -o 'class="au-tier">浮いてるガラス<' | wc -l | tr -d ' ')
nt2=$(printf '%s' "$pv" | grep -o 'class="au-tier">ソフトガラス<' | wc -l | tr -d ' ')
nt3=$(printf '%s' "$pv" | grep -o 'class="au-tier">不透明<' | wc -l | tr -d ' ')
[ "$nt1$nt2$nt3" = 222 ] && ok '三段のラベル（浮いてるガラス・ソフトガラス・不透明）を窓の中に 2 枚ずつ置く' || ng "三段のラベルが窓に 2 枚ずつない（浮いてる $nt1・ソフト $nt2・不透明 $nt3）"
chk '三段のラベル .au-tier は --mute・13px の説明の段・右上に重ねる（行を押し下げない）' '#app-ui \.au-tier,#app-ui \.au-pop-g span\.au-tier\{position:absolute;right:12px;top:8px;[^}]*font-size:var\(--app-desc\);font-weight:400;[^}]*color:var\(--mute\)' "$prev"
nsoft=$(printf '%s' "$pv" | grep -o 'class="au-body-g au-soft[^"]*"' | wc -l | tr -d ' ')
[ "$nsoft" = 2 ] && ok 'ソフトガラスは一覧の 1 面×2 枚（ガラスあり・フォールバック）' || ng "ソフトガラスの一覧が 2 枚でない（$nsoft）"
chk 'ログのカード .au-log-g は不透明の --surface・等幅 14px（文字が詰まった面。縁とハイライトは Dark の不透明の面の規則）' '^#app-ui \.au-log-g\{position:absolute;left:90px;width:min\(520px,43%\);top:297px;[^}]*background:var\(--surface\);font-family:var\(--font-mono\);font-size:14px;' "$prev"
notchk 'ログのカード .au-log-g にガラス・ソフトガラスを付けない（不透明の例）' 'class="au-log-g[^"]*au-(glass|soft)' "$prev"
nlog=$(printf '%s' "$pv" | grep -o 'class="au-log-g"' | wc -l | tr -d ' ')
[ "$nlog" = 2 ] && ok '不透明のログのカードは 1 面×2 枚（ガラスあり・フォールバック。三段の違いが見える）' || ng "不透明のログのカードが 2 枚でない（$nlog）"
chk 'ソフトガラスは浮いてるガラスより濃く縁も弱い（塗り .55 > .42・縁 .10 < .18・ハイライト .05 < .28）' '\[data-theme=dark\]\{[^}]*--surface-soft:rgba\(20,20,18,\.55\);--surface-soft-border:rgba\(255,255,255,\.10\);--surface-soft-highlight:rgba\(255,255,255,\.05\);' "$prev"
notchk 'ガラスの CSS に動き（transition・animation）を足していない' '\.au-glass[^{]*\{[^}]*(transition|animation)' "$prev"
nottext '#app-ui（index）に動きの節（motion・transition・animation）を足していない' "$au" '<h3>[^<]*(動き|モーション|アニメーション)'
# --mute #8b8b8e のコントラスト 4.5:1（表の data-cr の 2 色から計算し、書いてある比と一致するか・基準を超えるか）
cr=$(printf '%s' "$pv" | grep -o 'data-cr="#[0-9a-f]\{6\} #[0-9a-f]\{6\}">[0-9.]*:1' | sed 's/data-cr="//; s/">/ /; s/:1$//')
[ "$(printf '%s\n' "$cr" | wc -l | tr -d ' ')" -ge 8 ] && ok '--mute のコントラスト表に 8 行以上（面 7 + mute-on-soft 1）' || ng '--mute のコントラスト表の行が足りない'
printf '%s\n' "$cr" | while read -r fg bg stated; do
  calc=$(awk -v fg="$fg" -v bg="$bg" 'function lin(h,  v){v=h/255; return v<=0.03928 ? v/12.92 : ((v+0.055)/1.055)^2.4}
    function hx(t,  a,b){a=index("0123456789abcdef", substr(t,1,1))-1; b=index("0123456789abcdef", substr(t,2,1))-1; return a*16+b}
    function lum(c){return 0.2126*lin(hx(substr(c,2,2)))+0.7152*lin(hx(substr(c,4,2)))+0.0722*lin(hx(substr(c,6,2)))}
    BEGIN{a=lum(fg); b=lum(bg); if(a<b){t=a;a=b;b=t}; printf "%.2f", (a+0.05)/(b+0.05)}')
  if [ "$calc" = "$stated" ]; then echo "OK $fg $bg $calc"; else echo "NG $fg $bg 計算 $calc・記載 $stated"; fi
done > /tmp/check-app-ui-cr.$$
while read -r st fg bg rest; do
  if [ "$st" = OK ]; then ok "コントラスト: $fg を $bg の上に置く $rest:1（記載と計算が一致）"; else ng "コントラスト: $fg $bg $rest"; fi
done < /tmp/check-app-ui-cr.$$
# 4.5:1 以上でなければならない面（ページのインク・右上の光の中心・カード・ガラス）。--row-hover だけは 4.46 で届かず、--mute-on-soft に替える（表の判定どおり）
for bg in 0e0e0e 212121 1c1c1a 111110 1c1c1b 191917 1a1a19; do
  r=$(grep "^OK #8b8b8e #$bg " /tmp/check-app-ui-cr.$$ | awk '{print $4}')
  [ -n "$r" ] && awk -v r="$r" 'BEGIN{exit !(r>=4.5)}' && ok "--mute #8b8b8e は #$bg の上で 4.5:1 以上（$r:1）" || ng "--mute #8b8b8e は #$bg の上で 4.5:1 に届かない（$r）"
done
r=$(grep '^OK #9c9c9f #262624 ' /tmp/check-app-ui-cr.$$ | awk '{print $4}')
[ -n "$r" ] && awk -v r="$r" 'BEGIN{exit !(r>=4.5)}' && ok "--mute-on-soft（#9c9c9f）は --row-hover #262624 の上で 4.5:1 以上（$r:1）" || ng "--mute-on-soft が --row-hover の上で 4.5:1 に届かない（$r）"
# ソフトガラス rgba(20,20,18,.55) を右上の光の中心の上限 #212121 に重ねた色（#1a1a19）の上で、--ink 7:1・--mute 4.5:1 以上。選択行 #2a2a2a の上で --mute-on-soft 4.5:1 以上
for pair in "#ffffff #1a1a19 7" "#8b8b8e #1a1a19 4.5" "#9c9c9f #2a2a2a 4.5"; do
  set -- $pair
  calc=$(awk -v fg="$1" -v bg="$2" 'function lin(h,  v){v=h/255; return v<=0.03928 ? v/12.92 : ((v+0.055)/1.055)^2.4}
    function hx(t,  a,b){a=index("0123456789abcdef", substr(t,1,1))-1; b=index("0123456789abcdef", substr(t,2,1))-1; return a*16+b}
    function lum(c){return 0.2126*lin(hx(substr(c,2,2)))+0.7152*lin(hx(substr(c,4,2)))+0.0722*lin(hx(substr(c,6,2)))}
    BEGIN{a=lum(fg); b=lum(bg); if(a<b){t=a;a=b;b=t}; printf "%.2f", (a+0.05)/(b+0.05)}')
  awk -v r="$calc" -v m="$3" 'BEGIN{exit !(r>=m)}' && ok "ソフトガラス・選択行の上のコントラスト: $1 を $2 の上に置く $calc:1（$3:1 以上）" || ng "ソフトガラス・選択行の上のコントラスト: $1 を $2 の上に置く $calc:1（$3:1 に届かない）"
done
rm -f /tmp/check-app-ui-cr.$$
# (7) #100: アプリ窓見本と地だけの面。空の 3 面（.au-bg-dark・-light・-solid）はやめ、.au-win の中に地の層を置く。ガラスの見本 .au-gl より前に地だけの面を置く
nottext '空の 3 面見本（au-bg-page・-dark・-light・-solid・-pair）を HTML・CSS から外した' "$pv" 'au-bg-(page|dark|light|solid|pair)'
chk '.au-win は自分で background を塗らない（地の層を上から隠さない）。角・はみ出し・isolation だけ' '^#app-ui \.au-win\{position:relative;height:480px;border-radius:var\(--r-card\);overflow:hidden;isolation:isolate;color:var\(--ink\);font-weight:400\}$' "$prev"
notchk '.au-win・.au-win-bare に background を付けない（--page・--surface・色のどれでも）' '^#app-ui [^{]*\.au-win[^{]*\{[^}]*background' "$prev"
chk '地だけの面 .au-win-bare は高さだけを変える' '^#app-ui \.au-win-bare\{height:360px\}$' "$prev"
notchk '.au-win の地に transition・animation・backdrop-filter・background-attachment を付けない' '^#app-ui [^{]*\.au-(win|bg)[^{]*\{[^}]*(transition|animation|backdrop-filter|background-attachment)' "$prev"
chk '一覧 .au-body-g は幅 min(520px,43%) の左の柱（right を持たず、.au-win いっぱいに敷かない）。高さは中身に合わせる（height:auto・bottom なし）。塗りはソフトガラス .au-soft' '^#app-ui \.au-body-g\{position:absolute;left:90px;width:min\(520px,43%\);top:80px;height:auto;border-radius:var\(--r-card\);padding:20px 18px\}' "$prev"
notchk '一覧 .au-body-g に bottom を付けない（下まで伸ばさず、下の地の光を見せる）' '#app-ui \.au-body-g\{[^}]*(bottom:|min-height:)' "$prev"
chk '一覧 .au-body-g の上下の padding は 20px のまま' '^#app-ui \.au-body-g\{[^}]*padding:20px 18px\}' "$prev"
chk '選択行 .au-r.sel の補助文字は --mute-on-soft（通常行の補助文字は --mute のまま）' '#app-ui \.au-r span\{font-size:var\(--app-desc\);color:var\(--mute\)\}#app-ui \.au-r\.sel\{background:var\(--accent-soft\)\}#app-ui \.au-r\.sel span\{color:var\(--mute-on-soft\)\}' "$prev"
chk 'トースト .au-toast-g は .au-win の下中央（地の上）。一覧のカードの中に入れない' '^#app-ui \.au-toast-g\{position:absolute;left:50%;bottom:28px;transform:translateX\(-50%\)' "$prev"
ncard=$(printf '%s' "$pv" | grep -o '請求処理<span>下書き</span></div></div><div class="au-nav-g[^"]*"' | wc -l | tr -d ' ')
[ "$ncard" = 2 ] && ok '一覧 .au-body-g は 3 行で閉じてからナビ・バー・ポップオーバー・トースト（トーストはカードの外、.au-win の直下）' || ng "一覧のカードが 3 行で閉じていない（$ncard）"
notchk '一覧 .au-body-g に right を付けない（地を消さない）' '#app-ui \.au-body-g\{[^}]*(right:|inset:)' "$prev"
chk '窓の配置は large.html: ナビ left 14 / top 14 / bottom 14 / 64px' '^#app-ui \.au-nav-g\{left:14px;top:14px;bottom:14px;width:64px;' "$prev"
chk '窓の配置は large.html: 上のバー left 90 / right 14 / top 14 / 52px' '^#app-ui \.au-top-g\{left:90px;right:14px;top:14px;height:52px;' "$prev"
chk '窓の配置は large.html: ポップオーバー right 28 / top 88 / 280px' '#app-ui \.au-pop-g\{right:28px;top:88px;width:min\(280px,60%\);padding:16px;' "$prev"
chk '窓は 1 列（大きな光が見える幅）' '^#app-ui \.au-gl\{display:grid;grid-template-columns:minmax\(0,1fr\);gap:16px;margin-top:16px\}' "$prev"
chk '狭い幅（640px 以下）: 窓は 600px、一覧は残り幅（right を使わず width calc）、行は nowrap・ellipsis・状態は絶対配置、ポップオーバーは一覧の下（top 378px）、ログのカードも一覧と同じ幅で重ねない' '^@media\(max-width:640px\)\{#app-ui \.au-gl \.au-win\{height:600px\}#app-ui \.au-body-g,#app-ui \.au-log-g\{width:calc\(100% - 104px\)\}#app-ui \.au-r\{display:block;position:relative;height:40px;padding-right:68px;line-height:40px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis\}#app-ui \.au-r span\{position:absolute;right:12px;top:0;white-space:nowrap\}#app-ui \.au-pop-g\{left:90px;top:378px;width:calc\(100% - 104px\)\}\}$' "$prev"
lay='<div class="pgbg" aria-hidden="true"><div class="pgbg-tr"></div><div class="pgbg-bl"></div><div class="pgbg-ft"></div><div class="pgbg-fb"></div><div class="pgbg-gr"></div></div>'
nw=$(printf '%s' "$pv" | grep -o "<div class=\"au-win\"[^>]*>$lay<div class=\"au-body-g au-soft" | wc -l | tr -d ' ')
[ "$nw" = 2 ] && ok 'アプリ窓見本 2 枚（ガラスあり・フォールバック）は、最初の子が地の層（一覧より後ろ）' || ng "アプリ窓見本の最初の子が地の層でない（$nw）"
chk 'フォールバックの窓にも同じ地の層を置く' 'aria-label="backdrop-filter がない環境の見え方。地は同じで、ガラスの面が不透明の surface になる">'"$lay" "$prev"
chk '地だけの面は 1 つ。dark・中は 5 層だけ（文字や UI を置かない）' '<div class="au-win au-win-bare" data-theme="dark" role="img" aria-label="[^"]*">'"$lay"'</div>$' "$prev"
nb=$(grep -c 'au-win-bare' "$prev")
[ "$nb" = 2 ] && ok '地だけの面 au-win-bare は HTML に 1 つ（CSS 1 行 + 面 1）' || ng "au-win-bare の数が違う: $nb"
chk 'ガラス見本のキャプション: ソフトガラスは濃さ .55・縁 .10・影なし（.62 は残さない）' '濃さ \.55・縁 \.10・影なし' "$prev"
notchk 'ガラス見本のキャプションに旧値 濃さ .62 を残さない' '濃さ \.62' "$prev"
chk '地だけの面のキャプションは面の下・--mute' '#app-ui \.au-bg figcaption\{[^}]*color:var\(--mute\)\}' "$prev"
bg_rule=$(awk '/<h3 id="app-ui-glass">/{f=1} f&&/<p class="rule">/{print NR; exit}' "$prev")
bg_bg=$(grep -n -m1 '<div class="au-bg">' "$prev" | cut -d: -f1)
bg_gl=$(grep -n -m1 '<div class="au-gl"' "$prev" | cut -d: -f1)
if [ -n "$bg_rule" ] && [ -n "$bg_bg" ] && [ -n "$bg_gl" ] && [ "$bg_rule" -lt "$bg_bg" ] && [ "$bg_bg" -lt "$bg_gl" ]; then ok "地だけの面 .au-bg は #app-ui-glass の rule のあと・.au-gl より前（$bg_rule < $bg_bg < $bg_gl）"; else ng "地だけの面 .au-bg の位置が違う（rule: ${bg_rule:-なし}・au-bg: ${bg_bg:-なし}・au-gl: ${bg_gl:-なし}）"; fi
# (8) #102: Dark の不透明の面（--surface #1c1c1a の一覧・本文・表・カード・不透明モーダル）は、塗りをそのままに縁とハイライトを足す。行には付けない。Light は変えない
for f in "$idx" "$prev"; do
  n=$(basename "$f")
  chk "$n: Dark に --surface-border rgba(255,255,255,.08) と --surface-highlight rgba(255,255,255,.04) を定義（#102）" '^\[data-theme=dark\]\{[^}]*--surface-border:rgba\(255,255,255,\.08\);--surface-highlight:rgba\(255,255,255,\.04\);' "$f"
  notchk "$n: Light（:root）に --surface-border・--surface-highlight を定義しない（Light は枠なしのまま）" '^:root[^{]*\{[^}]*--surface-(border|highlight):' "$f"
  chk "$n: Dark の塗りは変えない（--surface #1c1c1a・--surface-sel #2a2a2a・--row-hover #262624・--accent-soft #2a2a2a）" '^\[data-theme=dark\]\{[^}]*--surface:#1c1c1a;--surface-sel:#2a2a2a;--row-hover:#262624;--border:#2a2a2a;--accent:#f5f5f4;--accent-soft:#2a2a2a;' "$f"
  notchk "$n: --surface-border はガラスの縁（.18）より弱い（.08 のまま。.1 以上にしない）" '--surface-border:rgba\(255,255,255,\.(1|2|3|4|5)' "$f"
done
inau '規定: Dark の面は三段・枠なしの一色の面を使わない（浮いてるガラス・ソフトガラス・不透明）' '<strong>Dark の面は三段にする。枠なしの一色の面は使わない。</strong>\(1\) 浮いてるガラス（ナビ・上のバー・ポップオーバー・モーダル・トースト・フローティングツールバー）は、下の「4」の値のまま。\(2\) <strong>ソフトガラス</strong>'
inau '規定: ソフトガラスの 4 値（--surface-soft .55・blur(20px) saturate(1.4)・縁 .10・ハイライト .05）' '<code>background: var\(--surface-soft\)</code>（<code>--surface-soft</code> = <code>rgba\(20, 20, 18, \.55\)</code>）・<code>backdrop-filter: blur\(20px\) saturate\(1\.4\)</code>・縁 <code>border: 1px solid var\(--surface-soft-border\)</code>（<code>--surface-soft-border</code> = <code>rgba\(255, 255, 255, \.10\)</code>）・上辺のハイライト <code>box-shadow: inset 0 1px 0 var\(--surface-soft-highlight\)</code>（<code>--surface-soft-highlight</code> = <code>rgba\(255, 255, 255, \.05\)</code>）'
inau '規定: 不透明は文字がびっしり詰まった面と白い中身の上のモーダル・縁 .08・ハイライト .04' '\(3\) <strong>不透明</strong>（ターミナル・ログ・コード・長い表・メール本文など文字がびっしり詰まった面と、白い中身の上のモーダル。塗りは <code>--surface</code> <code>#1c1c1a</code>）は、塗りをそのまま、縁 <code>border: 1px solid var\(--surface-border\)</code>（<code>--surface-border</code> = <code>rgba\(255, 255, 255, \.08\)</code>）と上辺のハイライト <code>box-shadow: inset 0 1px 0 var\(--surface-highlight\)</code>（<code>--surface-highlight</code> = <code>rgba\(255, 255, 255, \.04\)</code>）'
inau '規定: ソフトガラスは浮いてるガラスより濃く、縁も弱くする' '<strong>ソフトガラスは浮いてるガラスより濃く、縁も弱くする</strong>（塗り \.55 は \.42 より濃く、縁 \.10 は \.18 より、ハイライト \.05 は \.28 より弱い。影は浮いてるガラスだけで、ソフトガラスには付けない）'
floatex='下が写真・映像・白い資料になりうる画面で浮かぶものは例外で、不透明'
inau '規定: 一覧・カード・パネルは不透明にしない（下が写真・映像・白い資料になりうる浮かぶものは例外）' "<strong>一覧・カード・パネルは不透明にしない</strong>（$floatex。下の「4」）"
inau '規定: Dark の Do も一覧・カードは不透明にしない（浮かぶものは例外）' "一覧・カードはソフトガラスで、不透明にしない。$floatex"
n=$(printf '%s\n' "$pv" | grep -o "一覧・カード・パネルは不透明にしない（$floatex）" | wc -l | tr -d ' ')
[ "$n" = 2 ] && ok '見本の規定: 面の節の 2 か所（ルール・箇条書き）も一覧・カード・パネルは不透明にしない（浮かぶものは例外）' || ng "見本の面の節の「不透明にしない（例外）」が 2 か所でない（$n）"
for f in "$idx" "$prev"; do
  notchk "$(basename "$f"): 例外と食い違う「不透明は文字が詰まった面だけ」を残さない" '不透明(を使うの)?は文字が詰まった面だけ' "$f"
done
inau '規定: ソフトガラスも @supports not で #1c1c1a に縁とハイライトの形に落とす' 'ソフトガラスも <code>@supports not \(backdrop-filter: …\)</code> で、<code>#1c1c1a</code> に <code>--surface-border</code> と <code>--surface-highlight</code> を付けた形に落とす'
inau '規定: ソフトガラス上の文字のコントラスト（光の中心の合成後 #1a1a19 で --ink 17.42・--mute 5.13・選択行の --mute-on-soft 5.24）' 'ソフトガラス（\.55）の上は、右上の光の中心（<code>#212121</code>）に重ねた <code>#1a1a19</code> で <code>--ink</code> 17\.42:1・<code>--mute</code> 5\.13:1.*選択行（<code>#2a2a2a</code>）の上の <code>--mute-on-soft</code> は 5\.24:1'
inau '規定: Dark の Don'"'"'t に一覧・カード・パネルを不透明にしない（浮かぶものは例外）' "Dark で、一覧・カード・パネルを不透明にする（$floatex）"
inau '規定: 行には縁を付けない（ホバー #262624・選択 #2a2a2a は値も変えない）' '<strong>行には縁を付けない。</strong>行のホバー <code>--row-hover</code> <code>#262624</code>・選択 <code>--accent-soft</code> <code>#2a2a2a</code> は値も変えない'
inau '規定: ソフトガラスの上でも行のホバー #262624・選択 #2a2a2a のまま（沈まない）' 'ソフトガラスの上でも同じ。ソフトガラスは地と同じか少し暗いので、行は不透明の面の上より沈まない'
nottext '規定: ソフトガラス上の行の置き換え値（ホバー .07・選択 .09）を残さない' "$au" 'ホバー <code>rgba\(255, 255, 255, \.07\)</code>'
inau '規定: ソフトガラスは地と同じか少し暗い色味で、影は付けない' '影は浮いてるガラスだけで、ソフトガラスには付けない'
inau '規定: Light は枠なしのまま変えない' 'Light は枠なしのまま変えない'
inau '規定: 不透明のモーダル（backdrop-filter がない環境・白い内容の上）にも縁とハイライト' 'ガラスにしない不透明のモーダル.*縁 <code>--surface-border</code> とハイライト <code>--surface-highlight</code>'
inau '規定: ガラスを落とした不透明の面にも縁とハイライト' '落とした面にも縁 <code>--surface-border</code> とハイライト <code>--surface-highlight</code> を付ける'
intext '規定の CSS: 不透明の面の縁とハイライト' "$au1" '--surface-border: rgba\(255, 255, 255, \.08\);.*--surface-highlight: rgba\(255, 255, 255, \.04\);.*border: 1px solid var\(--surface-border\);.*box-shadow: inset 0 1px 0 var\(--surface-highlight\);'
intext '見本の CSS: 不透明の面の縁とハイライト・フォールバックにも同じ縁' "$pv1" '--surface-border: rgba\(255, 255, 255, \.08\);.*--surface-highlight: rgba\(255, 255, 255, \.04\);.*border: 1px solid var\(--surface-border\);.*box-shadow: inset 0 1px 0 var\(--surface-highlight\);.*\.glass \{ background: var\(--surface\); border-color: var\(--surface-border\);'
inpv '見本の規定: Dark は三段（ソフトガラス .55・.10・.05／不透明 .08・.04）・ソフトガラスは浮いてるガラスより濃く縁も弱い・一覧・カード・パネルは不透明にしない（浮かぶものは例外）・行には縁を付けない' '<strong>Dark は、枠なしの一色の面を使わない。面は三段。</strong>.*<code>--surface-soft</code> <code>rgba\(20, 20, 18, \.55\)</code>.*<code>--surface-soft-border</code> <code>rgba\(255, 255, 255, \.10\)</code>.*<code>--surface-soft-highlight</code> <code>rgba\(255, 255, 255, \.05\)</code>.*<code>--surface-border</code> <code>rgba\(255, 255, 255, \.08\)</code>.*<code>--surface-highlight</code> <code>rgba\(255, 255, 255, \.04\)</code>.*ソフトガラスは浮いてるガラスより濃く、縁も弱くする。一覧・カード・パネルは不透明にしない（下が写真・映像・白い資料になりうる画面で浮かぶものは例外で、不透明）.*行（ホバー <code>#262624</code>・選択 <code>#2a2a2a</code>）には縁を付けない'
inpv '見本の規定: 浮いてるガラスの列挙にフローティングツールバーがある' '\(1\) 浮いてるガラス（ナビ・上のバー・ポップオーバー・モーダル・トースト・フローティングツールバー）は今のまま'
intext '見本の表: --surface-border・--surface-highlight の行（Light はなし・Dark は .08 / .04）' "$pv1" '<code>--surface-border</code></td><td data-label="Light">なし.*data-hex="rgba\(255,255,255,\.08\)".*<code>--surface-highlight</code></td><td data-label="Light">なし.*data-hex="rgba\(255,255,255,\.04\)"'
chk 'index のコアトークンに --surface-border の見本' '<code class="tok">--surface-border</code>' "$idx"
chk 'index のコアトークンに --surface-highlight の見本' '<code class="tok">--surface-highlight</code>' "$idx"
chk 'index: Dark の不透明の面（.sw・.warn・.dd>div・.tbox・.rec・.nm-card・pre.code）に縁とハイライト（行は含めない）' '^\[data-theme=dark\] :is\(\.sw,\.warn,\.dd>div,\.tbox,\.rec,\.nm-card,pre\.code\)\{border:1px solid var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\)\}$' "$idx"
chk 'tokens-preview: Dark の不透明の面（.card・.note・.sw・.adm・ログのカード .au-log-g ほか。一覧 .au-body-g は含めない）に縁 1px とハイライト' '^\[data-theme=dark\] :is\(\.note,\.sw,\.card,\.adm,\.msheet,\.tbox,pre,#app-ui \.au-fig-card,#app-ui \.au-banner,#app-ui \.au-log-g,#states \.shback,#states \.np-card,#p2 \.chart,#p2 \.skel\)\{border:1px solid var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\)\}$' "$prev"
chk 'tokens-preview: Dark の不透明のモーダル・ダイアログ・ドロップダウンほかは縁の色を --surface-border にしてハイライトを足す（--shadow-modal は残す）' '^\[data-theme=dark\] :is\(#states \.zs \.mdl,[^)]*#states \.dlg,[^)]*\)\{border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\),var\(--shadow-modal\)\}$' "$prev"
chk 'tokens-preview: Dark の影なしの浮かぶ面（シート・.dd1・.dpn・.tip.alt・.cal）にも縁の色とハイライト' '^\[data-theme=dark\] :is\(\.sheet,[^)]*\)\{border-color:var\(--surface-border\);box-shadow:inset 0 1px 0 var\(--surface-highlight\)\}$' "$prev"
for f in "$idx" "$prev"; do
  n=$(basename "$f")
  notchk "$n: 縁とハイライトの規則に行（.au-r・.rw・.shrow・--row-hover・--accent-soft）を含めない" '^\[data-theme=dark\] :is\([^)]*(\.au-r|\.rw|\.shrow|row-hover|accent-soft)[^)]*\)\{' "$f"
  notchk "$n: Dark の縁・ハイライトの規則に動き（transition・animation）を付けない" '^\[data-theme=dark\] :is\([^)]*\)\{[^}]*(transition|animation)' "$f"
  notchk "$n: ガラスの縁（.18）を不透明の面の規則に使わない" '^\[data-theme=dark\] :is\([^)]*\)\{[^}]*rgba\(255, ?255, ?255, ?0?\.18\)' "$f"
done
notchk '.au-r（行）に border を付けない' '#app-ui \.au-r[^{]*\{[^}]*[;{ ]border(-(top|right|bottom|left|width|style|color))?:' "$prev"
# スクショ 3 点（1280 ダーク・--mute 4.5:1・backdrop-filter なしのフォールバック）
for n in glass mute-contrast fallback-no-backdrop-filter; do
  [ -s "$root/docs/pr-evidence/100/bg100-dark-1280-$n.png" ] && ok "docs/pr-evidence/100/bg100-dark-1280-$n.png がある" || ng "docs/pr-evidence/100/bg100-dark-1280-$n.png がない"
done
finish
