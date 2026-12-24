*>--- conformance-case
*> id: b3_item_1_first_characters
*> rules: [SR-B.3-1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
      *> A character of Annex B is an extended letter "if it exists in the implementor-defined compile-time
      *>   coded character set" (§2023:8.1.3.2 GR4a): the optional element of A.4.6, named in requires.
      *> §2023:B.3 SR1: its characters are permitted in a word with no restriction, where those of SR2
      *>   are permitted "except as the start character". The first and the last character of each range of each
      *>   row of the first list begins a data-name of its own. b3_item_1_characters has the characters between them.
      *> Fails if one of these characters is refused as the first character of a word: its data-name is then
      *>   no word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3FIRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 0-w1 PIC X VALUE "N".
       01 9-w2 PIC X VALUE "N".
       01 𞤀-w3 PIC X VALUE "N".
       01 𞥃-w4 PIC X VALUE "N".
       01 𞥋-w5 PIC X VALUE "N".
       01 𑜀-w6 PIC X VALUE "N".
       01 𑜚-w7 PIC X VALUE "N".
       01 𔐀-w8 PIC X VALUE "N".
       01 𔙆-w9 PIC X VALUE "N".
       01 ؠ-w10 PIC X VALUE "N".
       01 ؿ-w11 PIC X VALUE "N".
       01 ف-w12 PIC X VALUE "N".
       01 ي-w13 PIC X VALUE "N".
       01 ٮ-w14 PIC X VALUE "N".
       01 ٯ-w15 PIC X VALUE "N".
       01 ٱ-w16 PIC X VALUE "N".
       01 ۓ-w17 PIC X VALUE "N".
       01 ە-w18 PIC X VALUE "N".
       01 ۥ-w19 PIC X VALUE "N".
       01 ۦ-w20 PIC X VALUE "N".
       01 ۮ-w21 PIC X VALUE "N".
       01 ۯ-w22 PIC X VALUE "N".
       01 ۺ-w23 PIC X VALUE "N".
       01 ۼ-w24 PIC X VALUE "N".
       01 ۿ-w25 PIC X VALUE "N".
       01 ݐ-w26 PIC X VALUE "N".
       01 ݿ-w27 PIC X VALUE "N".
       01 ࢠ-w28 PIC X VALUE "N".
       01 ࢴ-w29 PIC X VALUE "N".
       01 ࢶ-w30 PIC X VALUE "N".
       01 ࣇ-w31 PIC X VALUE "N".
       01 ﭐ-w32 PIC X VALUE "N".
       01 ﮱ-w33 PIC X VALUE "N".
       01 ﯓ-w34 PIC X VALUE "N".
       01 ﱝ-w35 PIC X VALUE "N".
       01 ﱤ-w36 PIC X VALUE "N".
       01 ﴽ-w37 PIC X VALUE "N".
       01 ﵐ-w38 PIC X VALUE "N".
       01 ﶏ-w39 PIC X VALUE "N".
       01 ﶒ-w40 PIC X VALUE "N".
       01 ﷇ-w41 PIC X VALUE "N".
       01 ﷰ-w42 PIC X VALUE "N".
       01 ﷹ-w43 PIC X VALUE "N".
       01 ﹱ-w44 PIC X VALUE "N".
       01 ﹳ-w45 PIC X VALUE "N".
       01 ﹷ-w46 PIC X VALUE "N".
       01 ﹹ-w47 PIC X VALUE "N".
       01 ﹻ-w48 PIC X VALUE "N".
       01 ﹽ-w49 PIC X VALUE "N".
       01 ﹿ-w50 PIC X VALUE "N".
       01 ﻼ-w51 PIC X VALUE "N".
       01 𞸀-w52 PIC X VALUE "N".
       01 𞸃-w53 PIC X VALUE "N".
       01 𞸅-w54 PIC X VALUE "N".
       01 𞸟-w55 PIC X VALUE "N".
       01 𞸡-w56 PIC X VALUE "N".
       01 𞸢-w57 PIC X VALUE "N".
       01 𞸤-w58 PIC X VALUE "N".
       01 𞸧-w59 PIC X VALUE "N".
       01 𞸩-w60 PIC X VALUE "N".
       01 𞸲-w61 PIC X VALUE "N".
       01 𞸴-w62 PIC X VALUE "N".
       01 𞸷-w63 PIC X VALUE "N".
       01 𞸹-w64 PIC X VALUE "N".
       01 𞸻-w65 PIC X VALUE "N".
       01 𞹂-w66 PIC X VALUE "N".
       01 𞹇-w67 PIC X VALUE "N".
       01 𞹉-w68 PIC X VALUE "N".
       01 𞹋-w69 PIC X VALUE "N".
       01 𞹍-w70 PIC X VALUE "N".
       01 𞹏-w71 PIC X VALUE "N".
       01 𞹑-w72 PIC X VALUE "N".
       01 𞹒-w73 PIC X VALUE "N".
       01 𞹔-w74 PIC X VALUE "N".
       01 𞹗-w75 PIC X VALUE "N".
       01 𞹙-w76 PIC X VALUE "N".
       01 𞹛-w77 PIC X VALUE "N".
       01 𞹝-w78 PIC X VALUE "N".
       01 𞹟-w79 PIC X VALUE "N".
       01 𞹡-w80 PIC X VALUE "N".
       01 𞹢-w81 PIC X VALUE "N".
       01 𞹤-w82 PIC X VALUE "N".
       01 𞹧-w83 PIC X VALUE "N".
       01 𞹪-w84 PIC X VALUE "N".
       01 𞹬-w85 PIC X VALUE "N".
       01 𞹲-w86 PIC X VALUE "N".
       01 𞹴-w87 PIC X VALUE "N".
       01 𞹷-w88 PIC X VALUE "N".
       01 𞹹-w89 PIC X VALUE "N".
       01 𞹼-w90 PIC X VALUE "N".
       01 𞹾-w91 PIC X VALUE "N".
       01 𞺀-w92 PIC X VALUE "N".
       01 𞺉-w93 PIC X VALUE "N".
       01 𞺋-w94 PIC X VALUE "N".
       01 𞺛-w95 PIC X VALUE "N".
       01 𞺡-w96 PIC X VALUE "N".
       01 𞺣-w97 PIC X VALUE "N".
       01 𞺥-w98 PIC X VALUE "N".
       01 𞺩-w99 PIC X VALUE "N".
       01 𞺫-w100 PIC X VALUE "N".
       01 𞺻-w101 PIC X VALUE "N".
       01 Ա-w102 PIC X VALUE "N".
       01 Ֆ-w103 PIC X VALUE "N".
       01 ՙ-w104 PIC X VALUE "N".
       01 ՠ-w105 PIC X VALUE "N".
       01 ֈ-w106 PIC X VALUE "N".
       01 ﬓ-w107 PIC X VALUE "N".
       01 ﬗ-w108 PIC X VALUE "N".
       01 𐬀-w109 PIC X VALUE "N".
       01 𐬵-w110 PIC X VALUE "N".
       01 ᬅ-w111 PIC X VALUE "N".
       01 ᬳ-w112 PIC X VALUE "N".
       01 ᭅ-w113 PIC X VALUE "N".
       01 ᭋ-w114 PIC X VALUE "N".
       01 ꚠ-w115 PIC X VALUE "N".
       01 ꛯ-w116 PIC X VALUE "N".
       01 𖠀-w117 PIC X VALUE "N".
       01 𖨸-w118 PIC X VALUE "N".
       01 𖫐-w119 PIC X VALUE "N".
       01 𖫭-w120 PIC X VALUE "N".
       01 ᯀ-w121 PIC X VALUE "N".
       01 ᯥ-w122 PIC X VALUE "N".
       01 ঀ-w123 PIC X VALUE "N".
       01 অ-w124 PIC X VALUE "N".
       01 ঌ-w125 PIC X VALUE "N".
       01 এ-w126 PIC X VALUE "N".
       01 ঐ-w127 PIC X VALUE "N".
       01 ও-w128 PIC X VALUE "N".
       01 ন-w129 PIC X VALUE "N".
       01 প-w130 PIC X VALUE "N".
       01 র-w131 PIC X VALUE "N".
       01 ল-w132 PIC X VALUE "N".
       01 শ-w133 PIC X VALUE "N".
       01 হ-w134 PIC X VALUE "N".
       01 ঽ-w135 PIC X VALUE "N".
       01 ৎ-w136 PIC X VALUE "N".
       01 ড়-w137 PIC X VALUE "N".
       01 ঢ়-w138 PIC X VALUE "N".
       01 য়-w139 PIC X VALUE "N".
       01 ৡ-w140 PIC X VALUE "N".
       01 ৰ-w141 PIC X VALUE "N".
       01 ৱ-w142 PIC X VALUE "N".
       01 ৼ-w143 PIC X VALUE "N".
       01 𑰀-w144 PIC X VALUE "N".
       01 𑰈-w145 PIC X VALUE "N".
       01 𑰊-w146 PIC X VALUE "N".
       01 𑰮-w147 PIC X VALUE "N".
       01 𑱀-w148 PIC X VALUE "N".
       01 ㄅ-w149 PIC X VALUE "N".
       01 ㄯ-w150 PIC X VALUE "N".
       01 ㆠ-w151 PIC X VALUE "N".
       01 ㆿ-w152 PIC X VALUE "N".
       01 𑀃-w153 PIC X VALUE "N".
       01 𑀷-w154 PIC X VALUE "N".
       01 ᨀ-w155 PIC X VALUE "N".
       01 ᨖ-w156 PIC X VALUE "N".
       01 ᝀ-w157 PIC X VALUE "N".
       01 ᝑ-w158 PIC X VALUE "N".
       01 ᐁ-w159 PIC X VALUE "N".
       01 ᙬ-w160 PIC X VALUE "N".
       01 ᙯ-w161 PIC X VALUE "N".
       01 ᙿ-w162 PIC X VALUE "N".
       01 ᢰ-w163 PIC X VALUE "N".
       01 ᣵ-w164 PIC X VALUE "N".
       01 𐊠-w165 PIC X VALUE "N".
       01 𐋐-w166 PIC X VALUE "N".
       01 𐔰-w167 PIC X VALUE "N".
       01 𐕣-w168 PIC X VALUE "N".
       01 𑄃-w169 PIC X VALUE "N".
       01 𑄦-w170 PIC X VALUE "N".
       01 𑅄-w171 PIC X VALUE "N".
       01 𑅇-w172 PIC X VALUE "N".
       01 ꨀ-w173 PIC X VALUE "N".
       01 ꨨ-w174 PIC X VALUE "N".
       01 ꩀ-w175 PIC X VALUE "N".
       01 ꩂ-w176 PIC X VALUE "N".
       01 ꩄ-w177 PIC X VALUE "N".
       01 ꩋ-w178 PIC X VALUE "N".
       01 Ꭰ-w179 PIC X VALUE "N".
       01 Ᏽ-w180 PIC X VALUE "N".
       01 ᏸ-w181 PIC X VALUE "N".
       01 ᏽ-w182 PIC X VALUE "N".
       01 ꭰ-w183 PIC X VALUE "N".
       01 ꮿ-w184 PIC X VALUE "N".
       01 𐾰-w185 PIC X VALUE "N".
       01 𐿄-w186 PIC X VALUE "N".
       01 µ-w187 PIC X VALUE "N".
       01 ʹ-w188 PIC X VALUE "N".
       01 ˁ-w189 PIC X VALUE "N".
       01 ˆ-w190 PIC X VALUE "N".
       01 ˑ-w191 PIC X VALUE "N".
       01 ˬ-w192 PIC X VALUE "N".
       01 ˮ-w193 PIC X VALUE "N".
       01 ʹ-w194 PIC X VALUE "N".
       01 ـ-w195 PIC X VALUE "N".
       01 ᳩ-w196 PIC X VALUE "N".
       01 ᳬ-w197 PIC X VALUE "N".
       01 ᳮ-w198 PIC X VALUE "N".
       01 ᳳ-w199 PIC X VALUE "N".
       01 ᳵ-w200 PIC X VALUE "N".
       01 ᳶ-w201 PIC X VALUE "N".
       01 ᳺ-w202 PIC X VALUE "N".
       01 ℂ-w203 PIC X VALUE "N".
       01 ℇ-w204 PIC X VALUE "N".
       01 ℊ-w205 PIC X VALUE "N".
       01 ℓ-w206 PIC X VALUE "N".
       01 ℕ-w207 PIC X VALUE "N".
       01 ℘-w208 PIC X VALUE "N".
       01 ℝ-w209 PIC X VALUE "N".
       01 ℤ-w210 PIC X VALUE "N".
       01 ℨ-w211 PIC X VALUE "N".
       01 ℬ-w212 PIC X VALUE "N".
       01 ℱ-w213 PIC X VALUE "N".
       01 ℳ-w214 PIC X VALUE "N".
       01 ℹ-w215 PIC X VALUE "N".
       01 ℼ-w216 PIC X VALUE "N".
       01 ℿ-w217 PIC X VALUE "N".
       01 ⅅ-w218 PIC X VALUE "N".
       01 ⅉ-w219 PIC X VALUE "N".
       01 〆-w220 PIC X VALUE "N".
       01 〱-w221 PIC X VALUE "N".
       01 〵-w222 PIC X VALUE "N".
       01 〼-w223 PIC X VALUE "N".
       01 ー-w224 PIC X VALUE "N".
       01 ꜗ-w225 PIC X VALUE "N".
       01 ꜟ-w226 PIC X VALUE "N".
       01 ꞈ-w227 PIC X VALUE "N".
       01 ꧏ-w228 PIC X VALUE "N".
       01 ｰ-w229 PIC X VALUE "N".
       01 𖿣-w230 PIC X VALUE "N".
       01 𝐀-w231 PIC X VALUE "N".
       01 𝑔-w232 PIC X VALUE "N".
       01 𝑖-w233 PIC X VALUE "N".
       01 𝒜-w234 PIC X VALUE "N".
       01 𝒞-w235 PIC X VALUE "N".
       01 𝒟-w236 PIC X VALUE "N".
       01 𝒢-w237 PIC X VALUE "N".
       01 𝒥-w238 PIC X VALUE "N".
       01 𝒦-w239 PIC X VALUE "N".
       01 𝒩-w240 PIC X VALUE "N".
       01 𝒬-w241 PIC X VALUE "N".
       01 𝒮-w242 PIC X VALUE "N".
       01 𝒹-w243 PIC X VALUE "N".
       01 𝒻-w244 PIC X VALUE "N".
       01 𝒽-w245 PIC X VALUE "N".
       01 𝓃-w246 PIC X VALUE "N".
       01 𝓅-w247 PIC X VALUE "N".
       01 𝔅-w248 PIC X VALUE "N".
       01 𝔇-w249 PIC X VALUE "N".
       01 𝔊-w250 PIC X VALUE "N".
       01 𝔍-w251 PIC X VALUE "N".
       01 𝔔-w252 PIC X VALUE "N".
       01 𝔖-w253 PIC X VALUE "N".
       01 𝔜-w254 PIC X VALUE "N".
       01 𝔞-w255 PIC X VALUE "N".
       01 𝔹-w256 PIC X VALUE "N".
       01 𝔻-w257 PIC X VALUE "N".
       01 𝔾-w258 PIC X VALUE "N".
       01 𝕀-w259 PIC X VALUE "N".
       01 𝕄-w260 PIC X VALUE "N".
       01 𝕆-w261 PIC X VALUE "N".
       01 𝕊-w262 PIC X VALUE "N".
       01 𝕐-w263 PIC X VALUE "N".
       01 𝕒-w264 PIC X VALUE "N".
       01 𝚥-w265 PIC X VALUE "N".
       01 𝚨-w266 PIC X VALUE "N".
       01 𝛀-w267 PIC X VALUE "N".
       01 𝛂-w268 PIC X VALUE "N".
       01 𝛚-w269 PIC X VALUE "N".
       01 𝛜-w270 PIC X VALUE "N".
       01 𝛺-w271 PIC X VALUE "N".
       01 𝛼-w272 PIC X VALUE "N".
       01 𝜔-w273 PIC X VALUE "N".
       01 𝜖-w274 PIC X VALUE "N".
       01 𝜴-w275 PIC X VALUE "N".
       01 𝜶-w276 PIC X VALUE "N".
       01 𝝎-w277 PIC X VALUE "N".
       01 𝝐-w278 PIC X VALUE "N".
       01 𝝮-w279 PIC X VALUE "N".
       01 𝝰-w280 PIC X VALUE "N".
       01 𝞈-w281 PIC X VALUE "N".
       01 𝞊-w282 PIC X VALUE "N".
       01 𝞨-w283 PIC X VALUE "N".
       01 𝞪-w284 PIC X VALUE "N".
       01 𝟂-w285 PIC X VALUE "N".
       01 𝟄-w286 PIC X VALUE "N".
       01 𝟋-w287 PIC X VALUE "N".
       01 Ϣ-w288 PIC X VALUE "N".
       01 ϯ-w289 PIC X VALUE "N".
       01 Ⲁ-w290 PIC X VALUE "N".
       01 ⳤ-w291 PIC X VALUE "N".
       01 Ⳬ-w292 PIC X VALUE "N".
       01 ⳮ-w293 PIC X VALUE "N".
       01 Ⳳ-w294 PIC X VALUE "N".
       01 ⳳ-w295 PIC X VALUE "N".
       01 𒀀-w296 PIC X VALUE "N".
       01 𒎙-w297 PIC X VALUE "N".
       01 𒐀-w298 PIC X VALUE "N".
       01 𒑮-w299 PIC X VALUE "N".
       01 𒒀-w300 PIC X VALUE "N".
       01 𒕃-w301 PIC X VALUE "N".
       01 𐠀-w302 PIC X VALUE "N".
       01 𐠅-w303 PIC X VALUE "N".
       01 𐠈-w304 PIC X VALUE "N".
       01 𐠊-w305 PIC X VALUE "N".
       01 𐠵-w306 PIC X VALUE "N".
       01 𐠷-w307 PIC X VALUE "N".
       01 𐠸-w308 PIC X VALUE "N".
       01 𐠼-w309 PIC X VALUE "N".
       01 𐠿-w310 PIC X VALUE "N".
       01 Ѐ-w311 PIC X VALUE "N".
       01 ҁ-w312 PIC X VALUE "N".
       01 Ҋ-w313 PIC X VALUE "N".
       01 ԯ-w314 PIC X VALUE "N".
       01 ᲀ-w315 PIC X VALUE "N".
       01 ᲈ-w316 PIC X VALUE "N".
       01 ᴫ-w317 PIC X VALUE "N".
       01 ᵸ-w318 PIC X VALUE "N".
       01 Ꙁ-w319 PIC X VALUE "N".
       01 ꙮ-w320 PIC X VALUE "N".
       01 ꙿ-w321 PIC X VALUE "N".
       01 ꚝ-w322 PIC X VALUE "N".
       01 𐐀-w323 PIC X VALUE "N".
       01 𐑏-w324 PIC X VALUE "N".
       01 ऄ-w325 PIC X VALUE "N".
       01 ह-w326 PIC X VALUE "N".
       01 ऽ-w327 PIC X VALUE "N".
       01 ॐ-w328 PIC X VALUE "N".
       01 क़-w329 PIC X VALUE "N".
       01 ॡ-w330 PIC X VALUE "N".
       01 ॱ-w331 PIC X VALUE "N".
       01 ॿ-w332 PIC X VALUE "N".
       01 ꣲ-w333 PIC X VALUE "N".
       01 ꣷ-w334 PIC X VALUE "N".
       01 ꣻ-w335 PIC X VALUE "N".
       01 ꣽ-w336 PIC X VALUE "N".
       01 ꣾ-w337 PIC X VALUE "N".
       01 𑤀-w338 PIC X VALUE "N".
       01 𑤆-w339 PIC X VALUE "N".
       01 𑤉-w340 PIC X VALUE "N".
       01 𑤌-w341 PIC X VALUE "N".
       01 𑤓-w342 PIC X VALUE "N".
       01 𑤕-w343 PIC X VALUE "N".
       01 𑤖-w344 PIC X VALUE "N".
       01 𑤘-w345 PIC X VALUE "N".
       01 𑤯-w346 PIC X VALUE "N".
       01 𑤿-w347 PIC X VALUE "N".
       01 𑥁-w348 PIC X VALUE "N".
       01 𑠀-w349 PIC X VALUE "N".
       01 𑠫-w350 PIC X VALUE "N".
       01 𛰀-w351 PIC X VALUE "N".
       01 𛱪-w352 PIC X VALUE "N".
       01 𛱰-w353 PIC X VALUE "N".
       01 𛱼-w354 PIC X VALUE "N".
       01 𛲀-w355 PIC X VALUE "N".
       01 𛲈-w356 PIC X VALUE "N".
       01 𛲐-w357 PIC X VALUE "N".
       01 𛲙-w358 PIC X VALUE "N".
       01 𓀀-w359 PIC X VALUE "N".
       01 𓐮-w360 PIC X VALUE "N".
       01 𐔀-w361 PIC X VALUE "N".
       01 𐔧-w362 PIC X VALUE "N".
       01 𐿠-w363 PIC X VALUE "N".
       01 𐿶-w364 PIC X VALUE "N".
       01 ሀ-w365 PIC X VALUE "N".
       01 ቈ-w366 PIC X VALUE "N".
       01 ቊ-w367 PIC X VALUE "N".
       01 ቍ-w368 PIC X VALUE "N".
       01 ቐ-w369 PIC X VALUE "N".
       01 ቖ-w370 PIC X VALUE "N".
       01 ቘ-w371 PIC X VALUE "N".
       01 ቚ-w372 PIC X VALUE "N".
       01 ቝ-w373 PIC X VALUE "N".
       01 በ-w374 PIC X VALUE "N".
       01 ኈ-w375 PIC X VALUE "N".
       01 ኊ-w376 PIC X VALUE "N".
       01 ኍ-w377 PIC X VALUE "N".
       01 ነ-w378 PIC X VALUE "N".
       01 ኰ-w379 PIC X VALUE "N".
       01 ኲ-w380 PIC X VALUE "N".
       01 ኵ-w381 PIC X VALUE "N".
       01 ኸ-w382 PIC X VALUE "N".
       01 ኾ-w383 PIC X VALUE "N".
       01 ዀ-w384 PIC X VALUE "N".
       01 ዂ-w385 PIC X VALUE "N".
       01 ዅ-w386 PIC X VALUE "N".
       01 ወ-w387 PIC X VALUE "N".
       01 ዖ-w388 PIC X VALUE "N".
       01 ዘ-w389 PIC X VALUE "N".
       01 ጐ-w390 PIC X VALUE "N".
       01 ጒ-w391 PIC X VALUE "N".
       01 ጕ-w392 PIC X VALUE "N".
       01 ጘ-w393 PIC X VALUE "N".
       01 ፚ-w394 PIC X VALUE "N".
       01 ᎀ-w395 PIC X VALUE "N".
       01 ᎏ-w396 PIC X VALUE "N".
       01 ⶀ-w397 PIC X VALUE "N".
       01 ⶖ-w398 PIC X VALUE "N".
       01 ⶠ-w399 PIC X VALUE "N".
       01 ⶦ-w400 PIC X VALUE "N".
       01 ⶨ-w401 PIC X VALUE "N".
       01 ⶮ-w402 PIC X VALUE "N".
       01 ⶰ-w403 PIC X VALUE "N".
       01 ⶶ-w404 PIC X VALUE "N".
       01 ⶸ-w405 PIC X VALUE "N".
       01 ⶾ-w406 PIC X VALUE "N".
       01 ⷀ-w407 PIC X VALUE "N".
       01 ⷆ-w408 PIC X VALUE "N".
       01 ⷈ-w409 PIC X VALUE "N".
       01 ⷎ-w410 PIC X VALUE "N".
       01 ⷐ-w411 PIC X VALUE "N".
       01 ⷖ-w412 PIC X VALUE "N".
       01 ⷘ-w413 PIC X VALUE "N".
       01 ⷞ-w414 PIC X VALUE "N".
       01 ꬁ-w415 PIC X VALUE "N".
       01 ꬆ-w416 PIC X VALUE "N".
       01 ꬉ-w417 PIC X VALUE "N".
       01 ꬎ-w418 PIC X VALUE "N".
       01 ꬑ-w419 PIC X VALUE "N".
       01 ꬖ-w420 PIC X VALUE "N".
       01 ꬠ-w421 PIC X VALUE "N".
       01 ꬦ-w422 PIC X VALUE "N".
       01 ꬨ-w423 PIC X VALUE "N".
       01 ꬮ-w424 PIC X VALUE "N".
       01 Ⴀ-w425 PIC X VALUE "N".
       01 Ⴥ-w426 PIC X VALUE "N".
       01 Ⴧ-w427 PIC X VALUE "N".
       01 Ⴭ-w428 PIC X VALUE "N".
       01 ა-w429 PIC X VALUE "N".
       01 ჺ-w430 PIC X VALUE "N".
       01 ჼ-w431 PIC X VALUE "N".
       01 ჿ-w432 PIC X VALUE "N".
       01 Ა-w433 PIC X VALUE "N".
       01 Ჺ-w434 PIC X VALUE "N".
       01 Ჽ-w435 PIC X VALUE "N".
       01 Ჿ-w436 PIC X VALUE "N".
       01 ⴀ-w437 PIC X VALUE "N".
       01 ⴥ-w438 PIC X VALUE "N".
       01 ⴧ-w439 PIC X VALUE "N".
       01 ⴭ-w440 PIC X VALUE "N".
       01 Ⰰ-w441 PIC X VALUE "N".
       01 Ⱞ-w442 PIC X VALUE "N".
       01 ⰰ-w443 PIC X VALUE "N".
       01 ⱞ-w444 PIC X VALUE "N".
       01 𐌰-w445 PIC X VALUE "N".
       01 𐍊-w446 PIC X VALUE "N".
       01 𑌅-w447 PIC X VALUE "N".
       01 𑌌-w448 PIC X VALUE "N".
       01 𑌏-w449 PIC X VALUE "N".
       01 𑌐-w450 PIC X VALUE "N".
       01 𑌓-w451 PIC X VALUE "N".
       01 𑌨-w452 PIC X VALUE "N".
       01 𑌪-w453 PIC X VALUE "N".
       01 𑌰-w454 PIC X VALUE "N".
       01 𑌲-w455 PIC X VALUE "N".
       01 𑌳-w456 PIC X VALUE "N".
       01 𑌵-w457 PIC X VALUE "N".
       01 𑌹-w458 PIC X VALUE "N".
       01 𑌽-w459 PIC X VALUE "N".
       01 𑍐-w460 PIC X VALUE "N".
       01 𑍝-w461 PIC X VALUE "N".
       01 𑍡-w462 PIC X VALUE "N".
       01 Ͱ-w463 PIC X VALUE "N".
       01 ͳ-w464 PIC X VALUE "N".
       01 Ͷ-w465 PIC X VALUE "N".
       01 ͷ-w466 PIC X VALUE "N".
       01 ͻ-w467 PIC X VALUE "N".
       01 ͽ-w468 PIC X VALUE "N".
       01 Ϳ-w469 PIC X VALUE "N".
       01 Ά-w470 PIC X VALUE "N".
       01 Έ-w471 PIC X VALUE "N".
       01 Ί-w472 PIC X VALUE "N".
       01 Ό-w473 PIC X VALUE "N".
       01 Ύ-w474 PIC X VALUE "N".
       01 Ρ-w475 PIC X VALUE "N".
       01 Σ-w476 PIC X VALUE "N".
       01 ϡ-w477 PIC X VALUE "N".
       01 ϰ-w478 PIC X VALUE "N".
       01 ϵ-w479 PIC X VALUE "N".
       01 Ϸ-w480 PIC X VALUE "N".
       01 Ͽ-w481 PIC X VALUE "N".
       01 ᴦ-w482 PIC X VALUE "N".
       01 ᴪ-w483 PIC X VALUE "N".
       01 ᵝ-w484 PIC X VALUE "N".
       01 ᵡ-w485 PIC X VALUE "N".
       01 ᵦ-w486 PIC X VALUE "N".
       01 ᵪ-w487 PIC X VALUE "N".
       01 ᶿ-w488 PIC X VALUE "N".
       01 ἀ-w489 PIC X VALUE "N".
       01 ἕ-w490 PIC X VALUE "N".
       01 Ἐ-w491 PIC X VALUE "N".
       01 Ἕ-w492 PIC X VALUE "N".
       01 ἠ-w493 PIC X VALUE "N".
       01 ὅ-w494 PIC X VALUE "N".
       01 Ὀ-w495 PIC X VALUE "N".
       01 Ὅ-w496 PIC X VALUE "N".
       01 ὐ-w497 PIC X VALUE "N".
       01 ὗ-w498 PIC X VALUE "N".
       01 Ὑ-w499 PIC X VALUE "N".
       01 Ὓ-w500 PIC X VALUE "N".
       01 Ὕ-w501 PIC X VALUE "N".
       01 Ὗ-w502 PIC X VALUE "N".
       01 ώ-w503 PIC X VALUE "N".
       01 ᾀ-w504 PIC X VALUE "N".
       01 ᾴ-w505 PIC X VALUE "N".
       01 ᾶ-w506 PIC X VALUE "N".
       01 ᾼ-w507 PIC X VALUE "N".
       01 ι-w508 PIC X VALUE "N".
       01 ῂ-w509 PIC X VALUE "N".
       01 ῄ-w510 PIC X VALUE "N".
       01 ῆ-w511 PIC X VALUE "N".
       01 ῌ-w512 PIC X VALUE "N".
       01 ῐ-w513 PIC X VALUE "N".
       01 ΐ-w514 PIC X VALUE "N".
       01 ῖ-w515 PIC X VALUE "N".
       01 Ί-w516 PIC X VALUE "N".
       01 ῠ-w517 PIC X VALUE "N".
       01 Ῥ-w518 PIC X VALUE "N".
       01 ῲ-w519 PIC X VALUE "N".
       01 ῴ-w520 PIC X VALUE "N".
       01 ῶ-w521 PIC X VALUE "N".
       01 ῼ-w522 PIC X VALUE "N".
       01 Ω-w523 PIC X VALUE "N".
       01 ꭥ-w524 PIC X VALUE "N".
       01 𐅀-w525 PIC X VALUE "N".
       01 𐅴-w526 PIC X VALUE "N".
       01 અ-w527 PIC X VALUE "N".
       01 ઍ-w528 PIC X VALUE "N".
       01 એ-w529 PIC X VALUE "N".
       01 ઑ-w530 PIC X VALUE "N".
       01 ઓ-w531 PIC X VALUE "N".
       01 ન-w532 PIC X VALUE "N".
       01 પ-w533 PIC X VALUE "N".
       01 ર-w534 PIC X VALUE "N".
       01 લ-w535 PIC X VALUE "N".
       01 ળ-w536 PIC X VALUE "N".
       01 વ-w537 PIC X VALUE "N".
       01 હ-w538 PIC X VALUE "N".
       01 ઽ-w539 PIC X VALUE "N".
       01 ૐ-w540 PIC X VALUE "N".
       01 ૠ-w541 PIC X VALUE "N".
       01 ૡ-w542 PIC X VALUE "N".
       01 ૹ-w543 PIC X VALUE "N".
       01 𑵠-w544 PIC X VALUE "N".
       01 𑵥-w545 PIC X VALUE "N".
       01 𑵧-w546 PIC X VALUE "N".
       01 𑵨-w547 PIC X VALUE "N".
       01 𑵪-w548 PIC X VALUE "N".
       01 𑶉-w549 PIC X VALUE "N".
       01 𑶘-w550 PIC X VALUE "N".
       01 ਅ-w551 PIC X VALUE "N".
       01 ਊ-w552 PIC X VALUE "N".
       01 ਏ-w553 PIC X VALUE "N".
       01 ਐ-w554 PIC X VALUE "N".
       01 ਓ-w555 PIC X VALUE "N".
       01 ਨ-w556 PIC X VALUE "N".
       01 ਪ-w557 PIC X VALUE "N".
       01 ਰ-w558 PIC X VALUE "N".
       01 ਲ-w559 PIC X VALUE "N".
       01 ਲ਼-w560 PIC X VALUE "N".
       01 ਵ-w561 PIC X VALUE "N".
       01 ਸ਼-w562 PIC X VALUE "N".
       01 ਸ-w563 PIC X VALUE "N".
       01 ਹ-w564 PIC X VALUE "N".
       01 ਖ਼-w565 PIC X VALUE "N".
       01 ੜ-w566 PIC X VALUE "N".
       01 ਫ਼-w567 PIC X VALUE "N".
       01 ੲ-w568 PIC X VALUE "N".
       01 ੴ-w569 PIC X VALUE "N".
       01 々-w570 PIC X VALUE "N".
       01 〇-w571 PIC X VALUE "N".
       01 〡-w572 PIC X VALUE "N".
       01 〩-w573 PIC X VALUE "N".
       01 〸-w574 PIC X VALUE "N".
       01 〻-w575 PIC X VALUE "N".
       01 㐀-w576 PIC X VALUE "N".
       01 䶿-w577 PIC X VALUE "N".
       01 一-w578 PIC X VALUE "N".
       01 鿼-w579 PIC X VALUE "N".
       01 豈-w580 PIC X VALUE "N".
       01 舘-w581 PIC X VALUE "N".
       01 並-w582 PIC X VALUE "N".
       01 龎-w583 PIC X VALUE "N".
       01 𠀀-w584 PIC X VALUE "N".
       01 𪛝-w585 PIC X VALUE "N".
       01 𪜀-w586 PIC X VALUE "N".
       01 𫜴-w587 PIC X VALUE "N".
       01 𫝀-w588 PIC X VALUE "N".
       01 𫠝-w589 PIC X VALUE "N".
       01 𫠠-w590 PIC X VALUE "N".
       01 𬺡-w591 PIC X VALUE "N".
       01 𬺰-w592 PIC X VALUE "N".
       01 𮯠-w593 PIC X VALUE "N".
       01 丽-w594 PIC X VALUE "N".
       01 𪘀-w595 PIC X VALUE "N".
       01 𰀀-w596 PIC X VALUE "N".
       01 𱍊-w597 PIC X VALUE "N".
       01 ᄀ-w598 PIC X VALUE "N".
       01 ᇿ-w599 PIC X VALUE "N".
       01 ㄱ-w600 PIC X VALUE "N".
       01 ㆎ-w601 PIC X VALUE "N".
       01 ꥠ-w602 PIC X VALUE "N".
       01 ꥼ-w603 PIC X VALUE "N".
       01 가-w604 PIC X VALUE "N".
       01 힣-w605 PIC X VALUE "N".
       01 ힰ-w606 PIC X VALUE "N".
       01 ퟆ-w607 PIC X VALUE "N".
       01 ퟋ-w608 PIC X VALUE "N".
       01 ퟻ-w609 PIC X VALUE "N".
       01 ﾠ-w610 PIC X VALUE "N".
       01 ﾾ-w611 PIC X VALUE "N".
       01 ￂ-w612 PIC X VALUE "N".
       01 ￇ-w613 PIC X VALUE "N".
       01 ￊ-w614 PIC X VALUE "N".
       01 ￏ-w615 PIC X VALUE "N".
       01 ￒ-w616 PIC X VALUE "N".
       01 ￗ-w617 PIC X VALUE "N".
       01 ￚ-w618 PIC X VALUE "N".
       01 ￜ-w619 PIC X VALUE "N".
       01 𐴀-w620 PIC X VALUE "N".
       01 𐴣-w621 PIC X VALUE "N".
       01 ᜠ-w622 PIC X VALUE "N".
       01 ᜱ-w623 PIC X VALUE "N".
       01 𐣠-w624 PIC X VALUE "N".
       01 𐣲-w625 PIC X VALUE "N".
       01 𐣴-w626 PIC X VALUE "N".
       01 𐣵-w627 PIC X VALUE "N".
       01 א-w628 PIC X VALUE "N".
       01 ת-w629 PIC X VALUE "N".
       01 ׯ-w630 PIC X VALUE "N".
       01 ײ-w631 PIC X VALUE "N".
       01 יִ-w632 PIC X VALUE "N".
       01 ײַ-w633 PIC X VALUE "N".
       01 ﬨ-w634 PIC X VALUE "N".
       01 שׁ-w635 PIC X VALUE "N".
       01 זּ-w636 PIC X VALUE "N".
       01 טּ-w637 PIC X VALUE "N".
       01 לּ-w638 PIC X VALUE "N".
       01 מּ-w639 PIC X VALUE "N".
       01 נּ-w640 PIC X VALUE "N".
       01 סּ-w641 PIC X VALUE "N".
       01 ףּ-w642 PIC X VALUE "N".
       01 פּ-w643 PIC X VALUE "N".
       01 צּ-w644 PIC X VALUE "N".
       01 ﭏ-w645 PIC X VALUE "N".
       01 ぁ-w646 PIC X VALUE "N".
       01 ゖ-w647 PIC X VALUE "N".
       01 ゝ-w648 PIC X VALUE "N".
       01 ゟ-w649 PIC X VALUE "N".
       01 𛀁-w650 PIC X VALUE "N".
       01 𛄞-w651 PIC X VALUE "N".
       01 𛅐-w652 PIC X VALUE "N".
       01 𛅒-w653 PIC X VALUE "N".
       01 𐡀-w654 PIC X VALUE "N".
       01 𐡕-w655 PIC X VALUE "N".
       01 𐭠-w656 PIC X VALUE "N".
       01 𐭲-w657 PIC X VALUE "N".
       01 𐭀-w658 PIC X VALUE "N".
       01 𐭕-w659 PIC X VALUE "N".
       01 ꦄ-w660 PIC X VALUE "N".
       01 ꦲ-w661 PIC X VALUE "N".
       01 𑂃-w662 PIC X VALUE "N".
       01 𑂯-w663 PIC X VALUE "N".
       01 ಀ-w664 PIC X VALUE "N".
       01 ಅ-w665 PIC X VALUE "N".
       01 ಌ-w666 PIC X VALUE "N".
       01 ಎ-w667 PIC X VALUE "N".
       01 ಐ-w668 PIC X VALUE "N".
       01 ಒ-w669 PIC X VALUE "N".
       01 ನ-w670 PIC X VALUE "N".
       01 ಪ-w671 PIC X VALUE "N".
       01 ಳ-w672 PIC X VALUE "N".
       01 ವ-w673 PIC X VALUE "N".
       01 ಹ-w674 PIC X VALUE "N".
       01 ಽ-w675 PIC X VALUE "N".
       01 ೞ-w676 PIC X VALUE "N".
       01 ೠ-w677 PIC X VALUE "N".
       01 ೡ-w678 PIC X VALUE "N".
       01 ೱ-w679 PIC X VALUE "N".
       01 ೲ-w680 PIC X VALUE "N".
       01 ァ-w681 PIC X VALUE "N".
       01 ヺ-w682 PIC X VALUE "N".
       01 ヽ-w683 PIC X VALUE "N".
       01 ヿ-w684 PIC X VALUE "N".
       01 ㇰ-w685 PIC X VALUE "N".
       01 ㇿ-w686 PIC X VALUE "N".
       01 ｦ-w687 PIC X VALUE "N".
       01 ｯ-w688 PIC X VALUE "N".
       01 ｱ-w689 PIC X VALUE "N".
       01 ﾝ-w690 PIC X VALUE "N".
       01 𛀀-w691 PIC X VALUE "N".
       01 𛅤-w692 PIC X VALUE "N".
       01 𛅧-w693 PIC X VALUE "N".
       01 ꤊ-w694 PIC X VALUE "N".
       01 ꤥ-w695 PIC X VALUE "N".
       01 𐨀-w696 PIC X VALUE "N".
       01 𐨐-w697 PIC X VALUE "N".
       01 𐨓-w698 PIC X VALUE "N".
       01 𐨕-w699 PIC X VALUE "N".
       01 𐨗-w700 PIC X VALUE "N".
       01 𐨙-w701 PIC X VALUE "N".
       01 𐨵-w702 PIC X VALUE "N".
       01 𘬀-w703 PIC X VALUE "N".
       01 𘳕-w704 PIC X VALUE "N".
       01 ក-w705 PIC X VALUE "N".
       01 ឳ-w706 PIC X VALUE "N".
       01 ៗ-w707 PIC X VALUE "N".
       01 ៜ-w708 PIC X VALUE "N".
       01 𑈀-w709 PIC X VALUE "N".
       01 𑈑-w710 PIC X VALUE "N".
       01 𑈓-w711 PIC X VALUE "N".
       01 𑈫-w712 PIC X VALUE "N".
       01 𑊰-w713 PIC X VALUE "N".
       01 𑋞-w714 PIC X VALUE "N".
       01 ກ-w715 PIC X VALUE "N".
       01 ຂ-w716 PIC X VALUE "N".
       01 ຄ-w717 PIC X VALUE "N".
       01 ຆ-w718 PIC X VALUE "N".
       01 ຊ-w719 PIC X VALUE "N".
       01 ຌ-w720 PIC X VALUE "N".
       01 ຣ-w721 PIC X VALUE "N".
       01 ລ-w722 PIC X VALUE "N".
       01 ວ-w723 PIC X VALUE "N".
       01 ະ-w724 PIC X VALUE "N".
       01 າ-w725 PIC X VALUE "N".
       01 ຽ-w726 PIC X VALUE "N".
       01 ເ-w727 PIC X VALUE "N".
       01 ໄ-w728 PIC X VALUE "N".
       01 ໆ-w729 PIC X VALUE "N".
       01 ໜ-w730 PIC X VALUE "N".
       01 ໟ-w731 PIC X VALUE "N".
       01 A-w732 PIC X VALUE "N".
       01 Z-w733 PIC X VALUE "N".
       01 a-w734 PIC X VALUE "N".
       01 z-w735 PIC X VALUE "N".
       01 ª-w736 PIC X VALUE "N".
       01 º-w737 PIC X VALUE "N".
       01 À-w738 PIC X VALUE "N".
       01 Ö-w739 PIC X VALUE "N".
       01 Ø-w740 PIC X VALUE "N".
       01 ö-w741 PIC X VALUE "N".
       01 ø-w742 PIC X VALUE "N".
       01 ʸ-w743 PIC X VALUE "N".
       01 ˠ-w744 PIC X VALUE "N".
       01 ˤ-w745 PIC X VALUE "N".
       01 ᴀ-w746 PIC X VALUE "N".
       01 ᴥ-w747 PIC X VALUE "N".
       01 ᴬ-w748 PIC X VALUE "N".
       01 ᵜ-w749 PIC X VALUE "N".
       01 ᵢ-w750 PIC X VALUE "N".
       01 ᵥ-w751 PIC X VALUE "N".
       01 ᵫ-w752 PIC X VALUE "N".
       01 ᵷ-w753 PIC X VALUE "N".
       01 ᵹ-w754 PIC X VALUE "N".
       01 ᶾ-w755 PIC X VALUE "N".
       01 Ḁ-w756 PIC X VALUE "N".
       01 ỿ-w757 PIC X VALUE "N".
       01 ⁱ-w758 PIC X VALUE "N".
       01 ⁿ-w759 PIC X VALUE "N".
       01 ₐ-w760 PIC X VALUE "N".
       01 ₜ-w761 PIC X VALUE "N".
       01 K-w762 PIC X VALUE "N".
       01 Å-w763 PIC X VALUE "N".
       01 Ⅎ-w764 PIC X VALUE "N".
       01 ⅎ-w765 PIC X VALUE "N".
       01 Ⅰ-w766 PIC X VALUE "N".
       01 ↈ-w767 PIC X VALUE "N".
       01 Ⱡ-w768 PIC X VALUE "N".
       01 Ɀ-w769 PIC X VALUE "N".
       01 Ꜣ-w770 PIC X VALUE "N".
       01 ꞇ-w771 PIC X VALUE "N".
       01 Ꞌ-w772 PIC X VALUE "N".
       01 ꞿ-w773 PIC X VALUE "N".
       01 Ꟃ-w774 PIC X VALUE "N".
       01 ꟊ-w775 PIC X VALUE "N".
       01 Ꟶ-w776 PIC X VALUE "N".
       01 ꟿ-w777 PIC X VALUE "N".
       01 ꬰ-w778 PIC X VALUE "N".
       01 ꭚ-w779 PIC X VALUE "N".
       01 ꭜ-w780 PIC X VALUE "N".
       01 ꭤ-w781 PIC X VALUE "N".
       01 ꭦ-w782 PIC X VALUE "N".
       01 ꭩ-w783 PIC X VALUE "N".
       01 ﬀ-w784 PIC X VALUE "N".
       01 ﬆ-w785 PIC X VALUE "N".
       01 Ａ-w786 PIC X VALUE "N".
       01 Ｚ-w787 PIC X VALUE "N".
       01 ａ-w788 PIC X VALUE "N".
       01 ｚ-w789 PIC X VALUE "N".
       01 ᰀ-w790 PIC X VALUE "N".
       01 ᰣ-w791 PIC X VALUE "N".
       01 ᱍ-w792 PIC X VALUE "N".
       01 ᱏ-w793 PIC X VALUE "N".
       01 ᤀ-w794 PIC X VALUE "N".
       01 ᤞ-w795 PIC X VALUE "N".
       01 𐘀-w796 PIC X VALUE "N".
       01 𐜶-w797 PIC X VALUE "N".
       01 𐝀-w798 PIC X VALUE "N".
       01 𐝕-w799 PIC X VALUE "N".
       01 𐝠-w800 PIC X VALUE "N".
       01 𐝧-w801 PIC X VALUE "N".
       01 𐀀-w802 PIC X VALUE "N".
       01 𐀋-w803 PIC X VALUE "N".
       01 𐀍-w804 PIC X VALUE "N".
       01 𐀦-w805 PIC X VALUE "N".
       01 𐀨-w806 PIC X VALUE "N".
       01 𐀺-w807 PIC X VALUE "N".
       01 𐀼-w808 PIC X VALUE "N".
       01 𐀽-w809 PIC X VALUE "N".
       01 𐀿-w810 PIC X VALUE "N".
       01 𐁍-w811 PIC X VALUE "N".
       01 𐁐-w812 PIC X VALUE "N".
       01 𐁝-w813 PIC X VALUE "N".
       01 𐂀-w814 PIC X VALUE "N".
       01 𐃺-w815 PIC X VALUE "N".
       01 ꓐ-w816 PIC X VALUE "N".
       01 ꓽ-w817 PIC X VALUE "N".
       01 𑾰-w818 PIC X VALUE "N".
       01 𐊀-w819 PIC X VALUE "N".
       01 𐊜-w820 PIC X VALUE "N".
       01 𐤠-w821 PIC X VALUE "N".
       01 𐤹-w822 PIC X VALUE "N".
       01 𑅐-w823 PIC X VALUE "N".
       01 𑅲-w824 PIC X VALUE "N".
       01 𑅶-w825 PIC X VALUE "N".
       01 𑻠-w826 PIC X VALUE "N".
       01 𑻲-w827 PIC X VALUE "N".
       01 ഄ-w828 PIC X VALUE "N".
       01 ഌ-w829 PIC X VALUE "N".
       01 എ-w830 PIC X VALUE "N".
       01 ഐ-w831 PIC X VALUE "N".
       01 ഒ-w832 PIC X VALUE "N".
       01 ഺ-w833 PIC X VALUE "N".
       01 ഽ-w834 PIC X VALUE "N".
       01 ൎ-w835 PIC X VALUE "N".
       01 ൔ-w836 PIC X VALUE "N".
       01 ൖ-w837 PIC X VALUE "N".
       01 ൟ-w838 PIC X VALUE "N".
       01 ൡ-w839 PIC X VALUE "N".
       01 ൺ-w840 PIC X VALUE "N".
       01 ൿ-w841 PIC X VALUE "N".
       01 ࡀ-w842 PIC X VALUE "N".
       01 ࡘ-w843 PIC X VALUE "N".
       01 𐫀-w844 PIC X VALUE "N".
       01 𐫇-w845 PIC X VALUE "N".
       01 𐫉-w846 PIC X VALUE "N".
       01 𐫤-w847 PIC X VALUE "N".
       01 𑱲-w848 PIC X VALUE "N".
       01 𑲏-w849 PIC X VALUE "N".
       01 𑴀-w850 PIC X VALUE "N".
       01 𑴆-w851 PIC X VALUE "N".
       01 𑴈-w852 PIC X VALUE "N".
       01 𑴉-w853 PIC X VALUE "N".
       01 𑴋-w854 PIC X VALUE "N".
       01 𑴰-w855 PIC X VALUE "N".
       01 𑵆-w856 PIC X VALUE "N".
       01 𖹀-w857 PIC X VALUE "N".
       01 𖹿-w858 PIC X VALUE "N".
       01 ꫠ-w859 PIC X VALUE "N".
       01 ꫪ-w860 PIC X VALUE "N".
       01 ꫲ-w861 PIC X VALUE "N".
       01 ꫴ-w862 PIC X VALUE "N".
       01 ꯀ-w863 PIC X VALUE "N".
       01 ꯢ-w864 PIC X VALUE "N".
       01 𞠀-w865 PIC X VALUE "N".
       01 𞣄-w866 PIC X VALUE "N".
       01 𐦠-w867 PIC X VALUE "N".
       01 𐦷-w868 PIC X VALUE "N".
       01 𐦾-w869 PIC X VALUE "N".
       01 𐦿-w870 PIC X VALUE "N".
       01 𐦀-w871 PIC X VALUE "N".
       01 𐦟-w872 PIC X VALUE "N".
       01 𖼀-w873 PIC X VALUE "N".
       01 𖽊-w874 PIC X VALUE "N".
       01 𖽐-w875 PIC X VALUE "N".
       01 𖾓-w876 PIC X VALUE "N".
       01 𖾟-w877 PIC X VALUE "N".
       01 𑘀-w878 PIC X VALUE "N".
       01 𑘯-w879 PIC X VALUE "N".
       01 𑙄-w880 PIC X VALUE "N".
       01 ᠠ-w881 PIC X VALUE "N".
       01 ᡸ-w882 PIC X VALUE "N".
       01 ᢀ-w883 PIC X VALUE "N".
       01 ᢨ-w884 PIC X VALUE "N".
       01 ᢪ-w885 PIC X VALUE "N".
       01 𖩀-w886 PIC X VALUE "N".
       01 𖩞-w887 PIC X VALUE "N".
       01 𑊀-w888 PIC X VALUE "N".
       01 𑊆-w889 PIC X VALUE "N".
       01 𑊈-w890 PIC X VALUE "N".
       01 𑊊-w891 PIC X VALUE "N".
       01 𑊍-w892 PIC X VALUE "N".
       01 𑊏-w893 PIC X VALUE "N".
       01 𑊝-w894 PIC X VALUE "N".
       01 𑊟-w895 PIC X VALUE "N".
       01 𑊨-w896 PIC X VALUE "N".
       01 က-w897 PIC X VALUE "N".
       01 ဪ-w898 PIC X VALUE "N".
       01 ဿ-w899 PIC X VALUE "N".
       01 ၐ-w900 PIC X VALUE "N".
       01 ၕ-w901 PIC X VALUE "N".
       01 ၚ-w902 PIC X VALUE "N".
       01 ၝ-w903 PIC X VALUE "N".
       01 ၡ-w904 PIC X VALUE "N".
       01 ၥ-w905 PIC X VALUE "N".
       01 ၦ-w906 PIC X VALUE "N".
       01 ၮ-w907 PIC X VALUE "N".
       01 ၰ-w908 PIC X VALUE "N".
       01 ၵ-w909 PIC X VALUE "N".
       01 ႁ-w910 PIC X VALUE "N".
       01 ႎ-w911 PIC X VALUE "N".
       01 ꧠ-w912 PIC X VALUE "N".
       01 ꧤ-w913 PIC X VALUE "N".
       01 ꧦ-w914 PIC X VALUE "N".
       01 ꧯ-w915 PIC X VALUE "N".
       01 ꧺ-w916 PIC X VALUE "N".
       01 ꧾ-w917 PIC X VALUE "N".
       01 ꩠ-w918 PIC X VALUE "N".
       01 ꩶ-w919 PIC X VALUE "N".
       01 ꩺ-w920 PIC X VALUE "N".
       01 ꩾ-w921 PIC X VALUE "N".
       01 ꩿ-w922 PIC X VALUE "N".
       01 𐢀-w923 PIC X VALUE "N".
       01 𐢞-w924 PIC X VALUE "N".
       01 𑦠-w925 PIC X VALUE "N".
       01 𑦧-w926 PIC X VALUE "N".
       01 𑦪-w927 PIC X VALUE "N".
       01 𑧐-w928 PIC X VALUE "N".
       01 𑧡-w929 PIC X VALUE "N".
       01 𑧣-w930 PIC X VALUE "N".
       01 ᦀ-w931 PIC X VALUE "N".
       01 ᦫ-w932 PIC X VALUE "N".
       01 ᦰ-w933 PIC X VALUE "N".
       01 ᧉ-w934 PIC X VALUE "N".
       01 𑐀-w935 PIC X VALUE "N".
       01 𑐴-w936 PIC X VALUE "N".
       01 𑑇-w937 PIC X VALUE "N".
       01 𑑊-w938 PIC X VALUE "N".
       01 𑑟-w939 PIC X VALUE "N".
       01 𑑡-w940 PIC X VALUE "N".
       01 ߊ-w941 PIC X VALUE "N".
       01 ߪ-w942 PIC X VALUE "N".
       01 ߴ-w943 PIC X VALUE "N".
       01 ߵ-w944 PIC X VALUE "N".
       01 ߺ-w945 PIC X VALUE "N".
       01 𖿡-w946 PIC X VALUE "N".
       01 𛅰-w947 PIC X VALUE "N".
       01 𛋻-w948 PIC X VALUE "N".
       01 𞄀-w949 PIC X VALUE "N".
       01 𞄬-w950 PIC X VALUE "N".
       01 𞄷-w951 PIC X VALUE "N".
       01 𞄽-w952 PIC X VALUE "N".
       01 𞅎-w953 PIC X VALUE "N".
       01 ᚁ-w954 PIC X VALUE "N".
       01 ᚚ-w955 PIC X VALUE "N".
       01 ᱚ-w956 PIC X VALUE "N".
       01 ᱽ-w957 PIC X VALUE "N".
       01 𐲀-w958 PIC X VALUE "N".
       01 𐲲-w959 PIC X VALUE "N".
       01 𐳀-w960 PIC X VALUE "N".
       01 𐳲-w961 PIC X VALUE "N".
       01 𐌀-w962 PIC X VALUE "N".
       01 𐌟-w963 PIC X VALUE "N".
       01 𐌭-w964 PIC X VALUE "N".
       01 𐌯-w965 PIC X VALUE "N".
       01 𐪀-w966 PIC X VALUE "N".
       01 𐪜-w967 PIC X VALUE "N".
       01 𐍐-w968 PIC X VALUE "N".
       01 𐍵-w969 PIC X VALUE "N".
       01 𐎠-w970 PIC X VALUE "N".
       01 𐏃-w971 PIC X VALUE "N".
       01 𐏈-w972 PIC X VALUE "N".
       01 𐏏-w973 PIC X VALUE "N".
       01 𐏑-w974 PIC X VALUE "N".
       01 𐏕-w975 PIC X VALUE "N".
       01 𐼀-w976 PIC X VALUE "N".
       01 𐼜-w977 PIC X VALUE "N".
       01 𐼧-w978 PIC X VALUE "N".
       01 𐩠-w979 PIC X VALUE "N".
       01 𐩼-w980 PIC X VALUE "N".
       01 𐰀-w981 PIC X VALUE "N".
       01 𐱈-w982 PIC X VALUE "N".
       01 ଅ-w983 PIC X VALUE "N".
       01 ଌ-w984 PIC X VALUE "N".
       01 ଏ-w985 PIC X VALUE "N".
       01 ଐ-w986 PIC X VALUE "N".
       01 ଓ-w987 PIC X VALUE "N".
       01 ନ-w988 PIC X VALUE "N".
       01 ପ-w989 PIC X VALUE "N".
       01 ର-w990 PIC X VALUE "N".
       01 ଲ-w991 PIC X VALUE "N".
       01 ଳ-w992 PIC X VALUE "N".
       01 ଵ-w993 PIC X VALUE "N".
       01 ହ-w994 PIC X VALUE "N".
       01 ଽ-w995 PIC X VALUE "N".
       01 ଡ଼-w996 PIC X VALUE "N".
       01 ଢ଼-w997 PIC X VALUE "N".
       01 ୟ-w998 PIC X VALUE "N".
       01 ୡ-w999 PIC X VALUE "N".
       01 ୱ-w1000 PIC X VALUE "N".
       01 𐒰-w1001 PIC X VALUE "N".
       01 𐓓-w1002 PIC X VALUE "N".
       01 𐓘-w1003 PIC X VALUE "N".
       01 𐓻-w1004 PIC X VALUE "N".
       01 𐒀-w1005 PIC X VALUE "N".
       01 𐒝-w1006 PIC X VALUE "N".
       01 𖬀-w1007 PIC X VALUE "N".
       01 𖬯-w1008 PIC X VALUE "N".
       01 𖭀-w1009 PIC X VALUE "N".
       01 𖭃-w1010 PIC X VALUE "N".
       01 𖭣-w1011 PIC X VALUE "N".
       01 𖭷-w1012 PIC X VALUE "N".
       01 𖭽-w1013 PIC X VALUE "N".
       01 𖮏-w1014 PIC X VALUE "N".
       01 𐡠-w1015 PIC X VALUE "N".
       01 𐡶-w1016 PIC X VALUE "N".
       01 𑫀-w1017 PIC X VALUE "N".
       01 𑫸-w1018 PIC X VALUE "N".
       01 ꡀ-w1019 PIC X VALUE "N".
       01 ꡳ-w1020 PIC X VALUE "N".
       01 𐤀-w1021 PIC X VALUE "N".
       01 𐤕-w1022 PIC X VALUE "N".
       01 𐮀-w1023 PIC X VALUE "N".
       01 𐮑-w1024 PIC X VALUE "N".
       01 ꤰ-w1025 PIC X VALUE "N".
       01 ꥆ-w1026 PIC X VALUE "N".
       01 ᚠ-w1027 PIC X VALUE "N".
       01 ᛪ-w1028 PIC X VALUE "N".
       01 ᛮ-w1029 PIC X VALUE "N".
       01 ᛸ-w1030 PIC X VALUE "N".
       01 ࠀ-w1031 PIC X VALUE "N".
       01 ࠕ-w1032 PIC X VALUE "N".
       01 ࠚ-w1033 PIC X VALUE "N".
       01 ࠤ-w1034 PIC X VALUE "N".
       01 ࠨ-w1035 PIC X VALUE "N".
       01 ꢂ-w1036 PIC X VALUE "N".
       01 ꢳ-w1037 PIC X VALUE "N".
       01 𑆃-w1038 PIC X VALUE "N".
       01 𑆲-w1039 PIC X VALUE "N".
       01 𑇁-w1040 PIC X VALUE "N".
       01 𑇄-w1041 PIC X VALUE "N".
       01 𑇚-w1042 PIC X VALUE "N".
       01 𑇜-w1043 PIC X VALUE "N".
       01 𐑐-w1044 PIC X VALUE "N".
       01 𐑿-w1045 PIC X VALUE "N".
       01 𑖀-w1046 PIC X VALUE "N".
       01 𑖮-w1047 PIC X VALUE "N".
       01 𑗘-w1048 PIC X VALUE "N".
       01 𑗛-w1049 PIC X VALUE "N".
       01 අ-w1050 PIC X VALUE "N".
       01 ඖ-w1051 PIC X VALUE "N".
       01 ක-w1052 PIC X VALUE "N".
       01 න-w1053 PIC X VALUE "N".
       01 ඳ-w1054 PIC X VALUE "N".
       01 ර-w1055 PIC X VALUE "N".
       01 ල-w1056 PIC X VALUE "N".
       01 ව-w1057 PIC X VALUE "N".
       01 ෆ-w1058 PIC X VALUE "N".
       01 𐼰-w1059 PIC X VALUE "N".
       01 𐽅-w1060 PIC X VALUE "N".
       01 𑃐-w1061 PIC X VALUE "N".
       01 𑃨-w1062 PIC X VALUE "N".
       01 𑩐-w1063 PIC X VALUE "N".
       01 𑩜-w1064 PIC X VALUE "N".
       01 𑪉-w1065 PIC X VALUE "N".
       01 𑪝-w1066 PIC X VALUE "N".
       01 ᮃ-w1067 PIC X VALUE "N".
       01 ᮠ-w1068 PIC X VALUE "N".
       01 ᮮ-w1069 PIC X VALUE "N".
       01 ᮯ-w1070 PIC X VALUE "N".
       01 ᮺ-w1071 PIC X VALUE "N".
       01 ᮿ-w1072 PIC X VALUE "N".
       01 ꠀ-w1073 PIC X VALUE "N".
       01 ꠁ-w1074 PIC X VALUE "N".
       01 ꠃ-w1075 PIC X VALUE "N".
       01 ꠅ-w1076 PIC X VALUE "N".
       01 ꠇ-w1077 PIC X VALUE "N".
       01 ꠊ-w1078 PIC X VALUE "N".
       01 ꠌ-w1079 PIC X VALUE "N".
       01 ꠢ-w1080 PIC X VALUE "N".
       01 ܐ-w1081 PIC X VALUE "N".
       01 ܒ-w1082 PIC X VALUE "N".
       01 ܯ-w1083 PIC X VALUE "N".
       01 ݍ-w1084 PIC X VALUE "N".
       01 ݏ-w1085 PIC X VALUE "N".
       01 ࡠ-w1086 PIC X VALUE "N".
       01 ࡪ-w1087 PIC X VALUE "N".
       01 ᜀ-w1088 PIC X VALUE "N".
       01 ᜌ-w1089 PIC X VALUE "N".
       01 ᜎ-w1090 PIC X VALUE "N".
       01 ᜑ-w1091 PIC X VALUE "N".
       01 ᝠ-w1092 PIC X VALUE "N".
       01 ᝬ-w1093 PIC X VALUE "N".
       01 ᝮ-w1094 PIC X VALUE "N".
       01 ᝰ-w1095 PIC X VALUE "N".
       01 ᥐ-w1096 PIC X VALUE "N".
       01 ᥭ-w1097 PIC X VALUE "N".
       01 ᥰ-w1098 PIC X VALUE "N".
       01 ᥴ-w1099 PIC X VALUE "N".
       01 ᨠ-w1100 PIC X VALUE "N".
       01 ᩔ-w1101 PIC X VALUE "N".
       01 ᪧ-w1102 PIC X VALUE "N".
       01 ꪀ-w1103 PIC X VALUE "N".
       01 ꪯ-w1104 PIC X VALUE "N".
       01 ꪱ-w1105 PIC X VALUE "N".
       01 ꪵ-w1106 PIC X VALUE "N".
       01 ꪶ-w1107 PIC X VALUE "N".
       01 ꪹ-w1108 PIC X VALUE "N".
       01 ꪽ-w1109 PIC X VALUE "N".
       01 ꫀ-w1110 PIC X VALUE "N".
       01 ꫂ-w1111 PIC X VALUE "N".
       01 ꫛ-w1112 PIC X VALUE "N".
       01 ꫝ-w1113 PIC X VALUE "N".
       01 𑚀-w1114 PIC X VALUE "N".
       01 𑚪-w1115 PIC X VALUE "N".
       01 𑚸-w1116 PIC X VALUE "N".
       01 ஃ-w1117 PIC X VALUE "N".
       01 அ-w1118 PIC X VALUE "N".
       01 ஊ-w1119 PIC X VALUE "N".
       01 எ-w1120 PIC X VALUE "N".
       01 ஐ-w1121 PIC X VALUE "N".
       01 ஒ-w1122 PIC X VALUE "N".
       01 க-w1123 PIC X VALUE "N".
       01 ங-w1124 PIC X VALUE "N".
       01 ச-w1125 PIC X VALUE "N".
       01 ஜ-w1126 PIC X VALUE "N".
       01 ஞ-w1127 PIC X VALUE "N".
       01 ட-w1128 PIC X VALUE "N".
       01 ண-w1129 PIC X VALUE "N".
       01 த-w1130 PIC X VALUE "N".
       01 ந-w1131 PIC X VALUE "N".
       01 ப-w1132 PIC X VALUE "N".
       01 ம-w1133 PIC X VALUE "N".
       01 ஹ-w1134 PIC X VALUE "N".
       01 ௐ-w1135 PIC X VALUE "N".
       01 𖿠-w1136 PIC X VALUE "N".
       01 𗀀-w1137 PIC X VALUE "N".
       01 𘟷-w1138 PIC X VALUE "N".
       01 𘠀-w1139 PIC X VALUE "N".
       01 𘫿-w1140 PIC X VALUE "N".
       01 𘴀-w1141 PIC X VALUE "N".
       01 𘴈-w1142 PIC X VALUE "N".
       01 అ-w1143 PIC X VALUE "N".
       01 ఌ-w1144 PIC X VALUE "N".
       01 ఎ-w1145 PIC X VALUE "N".
       01 ఐ-w1146 PIC X VALUE "N".
       01 ఒ-w1147 PIC X VALUE "N".
       01 న-w1148 PIC X VALUE "N".
       01 ప-w1149 PIC X VALUE "N".
       01 హ-w1150 PIC X VALUE "N".
       01 ఽ-w1151 PIC X VALUE "N".
       01 ౘ-w1152 PIC X VALUE "N".
       01 ౚ-w1153 PIC X VALUE "N".
       01 ౠ-w1154 PIC X VALUE "N".
       01 ౡ-w1155 PIC X VALUE "N".
       01 ހ-w1156 PIC X VALUE "N".
       01 ޥ-w1157 PIC X VALUE "N".
       01 ޱ-w1158 PIC X VALUE "N".
       01 ก-w1159 PIC X VALUE "N".
       01 ะ-w1160 PIC X VALUE "N".
       01 า-w1161 PIC X VALUE "N".
       01 เ-w1162 PIC X VALUE "N".
       01 ๆ-w1163 PIC X VALUE "N".
       01 ༀ-w1164 PIC X VALUE "N".
       01 ཀ-w1165 PIC X VALUE "N".
       01 ཇ-w1166 PIC X VALUE "N".
       01 ཉ-w1167 PIC X VALUE "N".
       01 ཬ-w1168 PIC X VALUE "N".
       01 ྈ-w1169 PIC X VALUE "N".
       01 ྌ-w1170 PIC X VALUE "N".
       01 ⴰ-w1171 PIC X VALUE "N".
       01 ⵧ-w1172 PIC X VALUE "N".
       01 ⵯ-w1173 PIC X VALUE "N".
       01 𑒀-w1174 PIC X VALUE "N".
       01 𑒯-w1175 PIC X VALUE "N".
       01 𑓄-w1176 PIC X VALUE "N".
       01 𑓅-w1177 PIC X VALUE "N".
       01 𑓇-w1178 PIC X VALUE "N".
       01 𐎀-w1179 PIC X VALUE "N".
       01 𐎝-w1180 PIC X VALUE "N".
       01 ꔀ-w1181 PIC X VALUE "N".
       01 ꘌ-w1182 PIC X VALUE "N".
       01 ꘐ-w1183 PIC X VALUE "N".
       01 ꘟ-w1184 PIC X VALUE "N".
       01 ꘪ-w1185 PIC X VALUE "N".
       01 ꘫ-w1186 PIC X VALUE "N".
       01 𞋀-w1187 PIC X VALUE "N".
       01 𞋫-w1188 PIC X VALUE "N".
       01 𑢠-w1189 PIC X VALUE "N".
       01 𑣟-w1190 PIC X VALUE "N".
       01 𑣿-w1191 PIC X VALUE "N".
       01 𐺀-w1192 PIC X VALUE "N".
       01 𐺩-w1193 PIC X VALUE "N".
       01 𐺰-w1194 PIC X VALUE "N".
       01 𐺱-w1195 PIC X VALUE "N".
       01 ꀀ-w1196 PIC X VALUE "N".
       01 ꒌ-w1197 PIC X VALUE "N".
       01 𑨀-w1198 PIC X VALUE "N".
       01 𑨋-w1199 PIC X VALUE "N".
       01 𑨲-w1200 PIC X VALUE "N".
       01 𑨺-w1201 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "Y" TO 0-w1.
           MOVE "Y" TO 9-w2.
           IF 0-w1 = "Y"
              AND 9-w2 = "Y"
              DISPLAY "Basic Digits" END-IF.
           MOVE "Y" TO 𞤀-w3.
           MOVE "Y" TO 𞥃-w4.
           MOVE "Y" TO 𞥋-w5.
           IF 𞤀-w3 = "Y"
              AND 𞥃-w4 = "Y"
              AND 𞥋-w5 = "Y"
              DISPLAY "Adlam" END-IF.
           MOVE "Y" TO 𑜀-w6.
           MOVE "Y" TO 𑜚-w7.
           IF 𑜀-w6 = "Y"
              AND 𑜚-w7 = "Y"
              DISPLAY "Ahom" END-IF.
           MOVE "Y" TO 𔐀-w8.
           MOVE "Y" TO 𔙆-w9.
           IF 𔐀-w8 = "Y"
              AND 𔙆-w9 = "Y"
              DISPLAY "Anatolian_Hieroglyphs" END-IF.
           MOVE "Y" TO ؠ-w10.
           MOVE "Y" TO ؿ-w11.
           MOVE "Y" TO ف-w12.
           MOVE "Y" TO ي-w13.
           MOVE "Y" TO ٮ-w14.
           MOVE "Y" TO ٯ-w15.
           MOVE "Y" TO ٱ-w16.
           MOVE "Y" TO ۓ-w17.
           MOVE "Y" TO ە-w18.
           MOVE "Y" TO ۥ-w19.
           MOVE "Y" TO ۦ-w20.
           MOVE "Y" TO ۮ-w21.
           MOVE "Y" TO ۯ-w22.
           MOVE "Y" TO ۺ-w23.
           MOVE "Y" TO ۼ-w24.
           MOVE "Y" TO ۿ-w25.
           MOVE "Y" TO ݐ-w26.
           MOVE "Y" TO ݿ-w27.
           MOVE "Y" TO ࢠ-w28.
           MOVE "Y" TO ࢴ-w29.
           MOVE "Y" TO ࢶ-w30.
           MOVE "Y" TO ࣇ-w31.
           MOVE "Y" TO ﭐ-w32.
           MOVE "Y" TO ﮱ-w33.
           MOVE "Y" TO ﯓ-w34.
           MOVE "Y" TO ﱝ-w35.
           MOVE "Y" TO ﱤ-w36.
           MOVE "Y" TO ﴽ-w37.
           MOVE "Y" TO ﵐ-w38.
           MOVE "Y" TO ﶏ-w39.
           MOVE "Y" TO ﶒ-w40.
           MOVE "Y" TO ﷇ-w41.
           MOVE "Y" TO ﷰ-w42.
           MOVE "Y" TO ﷹ-w43.
           MOVE "Y" TO ﹱ-w44.
           MOVE "Y" TO ﹳ-w45.
           MOVE "Y" TO ﹷ-w46.
           MOVE "Y" TO ﹹ-w47.
           MOVE "Y" TO ﹻ-w48.
           MOVE "Y" TO ﹽ-w49.
           MOVE "Y" TO ﹿ-w50.
           MOVE "Y" TO ﻼ-w51.
           MOVE "Y" TO 𞸀-w52.
           MOVE "Y" TO 𞸃-w53.
           MOVE "Y" TO 𞸅-w54.
           MOVE "Y" TO 𞸟-w55.
           MOVE "Y" TO 𞸡-w56.
           MOVE "Y" TO 𞸢-w57.
           MOVE "Y" TO 𞸤-w58.
           MOVE "Y" TO 𞸧-w59.
           MOVE "Y" TO 𞸩-w60.
           MOVE "Y" TO 𞸲-w61.
           MOVE "Y" TO 𞸴-w62.
           MOVE "Y" TO 𞸷-w63.
           MOVE "Y" TO 𞸹-w64.
           MOVE "Y" TO 𞸻-w65.
           MOVE "Y" TO 𞹂-w66.
           MOVE "Y" TO 𞹇-w67.
           MOVE "Y" TO 𞹉-w68.
           MOVE "Y" TO 𞹋-w69.
           MOVE "Y" TO 𞹍-w70.
           MOVE "Y" TO 𞹏-w71.
           MOVE "Y" TO 𞹑-w72.
           MOVE "Y" TO 𞹒-w73.
           MOVE "Y" TO 𞹔-w74.
           MOVE "Y" TO 𞹗-w75.
           MOVE "Y" TO 𞹙-w76.
           MOVE "Y" TO 𞹛-w77.
           MOVE "Y" TO 𞹝-w78.
           MOVE "Y" TO 𞹟-w79.
           MOVE "Y" TO 𞹡-w80.
           MOVE "Y" TO 𞹢-w81.
           MOVE "Y" TO 𞹤-w82.
           MOVE "Y" TO 𞹧-w83.
           MOVE "Y" TO 𞹪-w84.
           MOVE "Y" TO 𞹬-w85.
           MOVE "Y" TO 𞹲-w86.
           MOVE "Y" TO 𞹴-w87.
           MOVE "Y" TO 𞹷-w88.
           MOVE "Y" TO 𞹹-w89.
           MOVE "Y" TO 𞹼-w90.
           MOVE "Y" TO 𞹾-w91.
           MOVE "Y" TO 𞺀-w92.
           MOVE "Y" TO 𞺉-w93.
           MOVE "Y" TO 𞺋-w94.
           MOVE "Y" TO 𞺛-w95.
           MOVE "Y" TO 𞺡-w96.
           MOVE "Y" TO 𞺣-w97.
           MOVE "Y" TO 𞺥-w98.
           MOVE "Y" TO 𞺩-w99.
           MOVE "Y" TO 𞺫-w100.
           MOVE "Y" TO 𞺻-w101.
           IF ؠ-w10 = "Y"
              AND ؿ-w11 = "Y"
              AND ف-w12 = "Y"
              AND ي-w13 = "Y"
              AND ٮ-w14 = "Y"
              AND ٯ-w15 = "Y"
              AND ٱ-w16 = "Y"
              AND ۓ-w17 = "Y"
              AND ە-w18 = "Y"
              AND ۥ-w19 = "Y"
              AND ۦ-w20 = "Y"
              AND ۮ-w21 = "Y"
              AND ۯ-w22 = "Y"
              AND ۺ-w23 = "Y"
              AND ۼ-w24 = "Y"
              AND ۿ-w25 = "Y"
              AND ݐ-w26 = "Y"
              AND ݿ-w27 = "Y"
              AND ࢠ-w28 = "Y"
              AND ࢴ-w29 = "Y"
              AND ࢶ-w30 = "Y"
              AND ࣇ-w31 = "Y"
              AND ﭐ-w32 = "Y"
              AND ﮱ-w33 = "Y"
              AND ﯓ-w34 = "Y"
              AND ﱝ-w35 = "Y"
              AND ﱤ-w36 = "Y"
              AND ﴽ-w37 = "Y"
              AND ﵐ-w38 = "Y"
              AND ﶏ-w39 = "Y"
              AND ﶒ-w40 = "Y"
              AND ﷇ-w41 = "Y"
              AND ﷰ-w42 = "Y"
              AND ﷹ-w43 = "Y"
              AND ﹱ-w44 = "Y"
              AND ﹳ-w45 = "Y"
              AND ﹷ-w46 = "Y"
              AND ﹹ-w47 = "Y"
              AND ﹻ-w48 = "Y"
              AND ﹽ-w49 = "Y"
              AND ﹿ-w50 = "Y"
              AND ﻼ-w51 = "Y"
              AND 𞸀-w52 = "Y"
              AND 𞸃-w53 = "Y"
              AND 𞸅-w54 = "Y"
              AND 𞸟-w55 = "Y"
              AND 𞸡-w56 = "Y"
              AND 𞸢-w57 = "Y"
              AND 𞸤-w58 = "Y"
              AND 𞸧-w59 = "Y"
              AND 𞸩-w60 = "Y"
              AND 𞸲-w61 = "Y"
              AND 𞸴-w62 = "Y"
              AND 𞸷-w63 = "Y"
              AND 𞸹-w64 = "Y"
              AND 𞸻-w65 = "Y"
              AND 𞹂-w66 = "Y"
              AND 𞹇-w67 = "Y"
              AND 𞹉-w68 = "Y"
              AND 𞹋-w69 = "Y"
              AND 𞹍-w70 = "Y"
              AND 𞹏-w71 = "Y"
              AND 𞹑-w72 = "Y"
              AND 𞹒-w73 = "Y"
              AND 𞹔-w74 = "Y"
              AND 𞹗-w75 = "Y"
              AND 𞹙-w76 = "Y"
              AND 𞹛-w77 = "Y"
              AND 𞹝-w78 = "Y"
              AND 𞹟-w79 = "Y"
              AND 𞹡-w80 = "Y"
              AND 𞹢-w81 = "Y"
              AND 𞹤-w82 = "Y"
              AND 𞹧-w83 = "Y"
              AND 𞹪-w84 = "Y"
              AND 𞹬-w85 = "Y"
              AND 𞹲-w86 = "Y"
              AND 𞹴-w87 = "Y"
              AND 𞹷-w88 = "Y"
              AND 𞹹-w89 = "Y"
              AND 𞹼-w90 = "Y"
              AND 𞹾-w91 = "Y"
              AND 𞺀-w92 = "Y"
              AND 𞺉-w93 = "Y"
              AND 𞺋-w94 = "Y"
              AND 𞺛-w95 = "Y"
              AND 𞺡-w96 = "Y"
              AND 𞺣-w97 = "Y"
              AND 𞺥-w98 = "Y"
              AND 𞺩-w99 = "Y"
              AND 𞺫-w100 = "Y"
              AND 𞺻-w101 = "Y"
              DISPLAY "Arabic" END-IF.
           MOVE "Y" TO Ա-w102.
           MOVE "Y" TO Ֆ-w103.
           MOVE "Y" TO ՙ-w104.
           MOVE "Y" TO ՠ-w105.
           MOVE "Y" TO ֈ-w106.
           MOVE "Y" TO ﬓ-w107.
           MOVE "Y" TO ﬗ-w108.
           IF Ա-w102 = "Y"
              AND Ֆ-w103 = "Y"
              AND ՙ-w104 = "Y"
              AND ՠ-w105 = "Y"
              AND ֈ-w106 = "Y"
              AND ﬓ-w107 = "Y"
              AND ﬗ-w108 = "Y"
              DISPLAY "Armenian" END-IF.
           MOVE "Y" TO 𐬀-w109.
           MOVE "Y" TO 𐬵-w110.
           IF 𐬀-w109 = "Y"
              AND 𐬵-w110 = "Y"
              DISPLAY "Avestan" END-IF.
           MOVE "Y" TO ᬅ-w111.
           MOVE "Y" TO ᬳ-w112.
           MOVE "Y" TO ᭅ-w113.
           MOVE "Y" TO ᭋ-w114.
           IF ᬅ-w111 = "Y"
              AND ᬳ-w112 = "Y"
              AND ᭅ-w113 = "Y"
              AND ᭋ-w114 = "Y"
              DISPLAY "Balinese" END-IF.
           MOVE "Y" TO ꚠ-w115.
           MOVE "Y" TO ꛯ-w116.
           MOVE "Y" TO 𖠀-w117.
           MOVE "Y" TO 𖨸-w118.
           IF ꚠ-w115 = "Y"
              AND ꛯ-w116 = "Y"
              AND 𖠀-w117 = "Y"
              AND 𖨸-w118 = "Y"
              DISPLAY "Bamum" END-IF.
           MOVE "Y" TO 𖫐-w119.
           MOVE "Y" TO 𖫭-w120.
           IF 𖫐-w119 = "Y"
              AND 𖫭-w120 = "Y"
              DISPLAY "Bassa_Vah" END-IF.
           MOVE "Y" TO ᯀ-w121.
           MOVE "Y" TO ᯥ-w122.
           IF ᯀ-w121 = "Y"
              AND ᯥ-w122 = "Y"
              DISPLAY "Batak" END-IF.
           MOVE "Y" TO ঀ-w123.
           MOVE "Y" TO অ-w124.
           MOVE "Y" TO ঌ-w125.
           MOVE "Y" TO এ-w126.
           MOVE "Y" TO ঐ-w127.
           MOVE "Y" TO ও-w128.
           MOVE "Y" TO ন-w129.
           MOVE "Y" TO প-w130.
           MOVE "Y" TO র-w131.
           MOVE "Y" TO ল-w132.
           MOVE "Y" TO শ-w133.
           MOVE "Y" TO হ-w134.
           MOVE "Y" TO ঽ-w135.
           MOVE "Y" TO ৎ-w136.
           MOVE "Y" TO ড়-w137.
           MOVE "Y" TO ঢ়-w138.
           MOVE "Y" TO য়-w139.
           MOVE "Y" TO ৡ-w140.
           MOVE "Y" TO ৰ-w141.
           MOVE "Y" TO ৱ-w142.
           MOVE "Y" TO ৼ-w143.
           IF ঀ-w123 = "Y"
              AND অ-w124 = "Y"
              AND ঌ-w125 = "Y"
              AND এ-w126 = "Y"
              AND ঐ-w127 = "Y"
              AND ও-w128 = "Y"
              AND ন-w129 = "Y"
              AND প-w130 = "Y"
              AND র-w131 = "Y"
              AND ল-w132 = "Y"
              AND শ-w133 = "Y"
              AND হ-w134 = "Y"
              AND ঽ-w135 = "Y"
              AND ৎ-w136 = "Y"
              AND ড়-w137 = "Y"
              AND ঢ়-w138 = "Y"
              AND য়-w139 = "Y"
              AND ৡ-w140 = "Y"
              AND ৰ-w141 = "Y"
              AND ৱ-w142 = "Y"
              AND ৼ-w143 = "Y"
              DISPLAY "Bengali" END-IF.
           MOVE "Y" TO 𑰀-w144.
           MOVE "Y" TO 𑰈-w145.
           MOVE "Y" TO 𑰊-w146.
           MOVE "Y" TO 𑰮-w147.
           MOVE "Y" TO 𑱀-w148.
           IF 𑰀-w144 = "Y"
              AND 𑰈-w145 = "Y"
              AND 𑰊-w146 = "Y"
              AND 𑰮-w147 = "Y"
              AND 𑱀-w148 = "Y"
              DISPLAY "Bhaiksuki" END-IF.
           MOVE "Y" TO ㄅ-w149.
           MOVE "Y" TO ㄯ-w150.
           MOVE "Y" TO ㆠ-w151.
           MOVE "Y" TO ㆿ-w152.
           IF ㄅ-w149 = "Y"
              AND ㄯ-w150 = "Y"
              AND ㆠ-w151 = "Y"
              AND ㆿ-w152 = "Y"
              DISPLAY "Bopomofo" END-IF.
           MOVE "Y" TO 𑀃-w153.
           MOVE "Y" TO 𑀷-w154.
           IF 𑀃-w153 = "Y"
              AND 𑀷-w154 = "Y"
              DISPLAY "Brahmi" END-IF.
           MOVE "Y" TO ᨀ-w155.
           MOVE "Y" TO ᨖ-w156.
           IF ᨀ-w155 = "Y"
              AND ᨖ-w156 = "Y"
              DISPLAY "Buginese" END-IF.
           MOVE "Y" TO ᝀ-w157.
           MOVE "Y" TO ᝑ-w158.
           IF ᝀ-w157 = "Y"
              AND ᝑ-w158 = "Y"
              DISPLAY "Buhid" END-IF.
           MOVE "Y" TO ᐁ-w159.
           MOVE "Y" TO ᙬ-w160.
           MOVE "Y" TO ᙯ-w161.
           MOVE "Y" TO ᙿ-w162.
           MOVE "Y" TO ᢰ-w163.
           MOVE "Y" TO ᣵ-w164.
           IF ᐁ-w159 = "Y"
              AND ᙬ-w160 = "Y"
              AND ᙯ-w161 = "Y"
              AND ᙿ-w162 = "Y"
              AND ᢰ-w163 = "Y"
              AND ᣵ-w164 = "Y"
              DISPLAY "Canadian_Aboriginal" END-IF.
           MOVE "Y" TO 𐊠-w165.
           MOVE "Y" TO 𐋐-w166.
           IF 𐊠-w165 = "Y"
              AND 𐋐-w166 = "Y"
              DISPLAY "Carian" END-IF.
           MOVE "Y" TO 𐔰-w167.
           MOVE "Y" TO 𐕣-w168.
           IF 𐔰-w167 = "Y"
              AND 𐕣-w168 = "Y"
              DISPLAY "Caucasian_Albanian" END-IF.
           MOVE "Y" TO 𑄃-w169.
           MOVE "Y" TO 𑄦-w170.
           MOVE "Y" TO 𑅄-w171.
           MOVE "Y" TO 𑅇-w172.
           IF 𑄃-w169 = "Y"
              AND 𑄦-w170 = "Y"
              AND 𑅄-w171 = "Y"
              AND 𑅇-w172 = "Y"
              DISPLAY "Chakma" END-IF.
           MOVE "Y" TO ꨀ-w173.
           MOVE "Y" TO ꨨ-w174.
           MOVE "Y" TO ꩀ-w175.
           MOVE "Y" TO ꩂ-w176.
           MOVE "Y" TO ꩄ-w177.
           MOVE "Y" TO ꩋ-w178.
           IF ꨀ-w173 = "Y"
              AND ꨨ-w174 = "Y"
              AND ꩀ-w175 = "Y"
              AND ꩂ-w176 = "Y"
              AND ꩄ-w177 = "Y"
              AND ꩋ-w178 = "Y"
              DISPLAY "Cham" END-IF.
           MOVE "Y" TO Ꭰ-w179.
           MOVE "Y" TO Ᏽ-w180.
           MOVE "Y" TO ᏸ-w181.
           MOVE "Y" TO ᏽ-w182.
           MOVE "Y" TO ꭰ-w183.
           MOVE "Y" TO ꮿ-w184.
           IF Ꭰ-w179 = "Y"
              AND Ᏽ-w180 = "Y"
              AND ᏸ-w181 = "Y"
              AND ᏽ-w182 = "Y"
              AND ꭰ-w183 = "Y"
              AND ꮿ-w184 = "Y"
              DISPLAY "Cherokee" END-IF.
           MOVE "Y" TO 𐾰-w185.
           MOVE "Y" TO 𐿄-w186.
           IF 𐾰-w185 = "Y"
              AND 𐿄-w186 = "Y"
              DISPLAY "Chorasmian" END-IF.
           MOVE "Y" TO µ-w187.
           MOVE "Y" TO ʹ-w188.
           MOVE "Y" TO ˁ-w189.
           MOVE "Y" TO ˆ-w190.
           MOVE "Y" TO ˑ-w191.
           MOVE "Y" TO ˬ-w192.
           MOVE "Y" TO ˮ-w193.
           MOVE "Y" TO ʹ-w194.
           MOVE "Y" TO ـ-w195.
           MOVE "Y" TO ᳩ-w196.
           MOVE "Y" TO ᳬ-w197.
           MOVE "Y" TO ᳮ-w198.
           MOVE "Y" TO ᳳ-w199.
           MOVE "Y" TO ᳵ-w200.
           MOVE "Y" TO ᳶ-w201.
           MOVE "Y" TO ᳺ-w202.
           MOVE "Y" TO ℂ-w203.
           MOVE "Y" TO ℇ-w204.
           MOVE "Y" TO ℊ-w205.
           MOVE "Y" TO ℓ-w206.
           MOVE "Y" TO ℕ-w207.
           MOVE "Y" TO ℘-w208.
           MOVE "Y" TO ℝ-w209.
           MOVE "Y" TO ℤ-w210.
           MOVE "Y" TO ℨ-w211.
           MOVE "Y" TO ℬ-w212.
           MOVE "Y" TO ℱ-w213.
           MOVE "Y" TO ℳ-w214.
           MOVE "Y" TO ℹ-w215.
           MOVE "Y" TO ℼ-w216.
           MOVE "Y" TO ℿ-w217.
           MOVE "Y" TO ⅅ-w218.
           MOVE "Y" TO ⅉ-w219.
           MOVE "Y" TO 〆-w220.
           MOVE "Y" TO 〱-w221.
           MOVE "Y" TO 〵-w222.
           MOVE "Y" TO 〼-w223.
           MOVE "Y" TO ー-w224.
           MOVE "Y" TO ꜗ-w225.
           MOVE "Y" TO ꜟ-w226.
           MOVE "Y" TO ꞈ-w227.
           MOVE "Y" TO ꧏ-w228.
           MOVE "Y" TO ｰ-w229.
           MOVE "Y" TO 𖿣-w230.
           MOVE "Y" TO 𝐀-w231.
           MOVE "Y" TO 𝑔-w232.
           MOVE "Y" TO 𝑖-w233.
           MOVE "Y" TO 𝒜-w234.
           MOVE "Y" TO 𝒞-w235.
           MOVE "Y" TO 𝒟-w236.
           MOVE "Y" TO 𝒢-w237.
           MOVE "Y" TO 𝒥-w238.
           MOVE "Y" TO 𝒦-w239.
           MOVE "Y" TO 𝒩-w240.
           MOVE "Y" TO 𝒬-w241.
           MOVE "Y" TO 𝒮-w242.
           MOVE "Y" TO 𝒹-w243.
           MOVE "Y" TO 𝒻-w244.
           MOVE "Y" TO 𝒽-w245.
           MOVE "Y" TO 𝓃-w246.
           MOVE "Y" TO 𝓅-w247.
           MOVE "Y" TO 𝔅-w248.
           MOVE "Y" TO 𝔇-w249.
           MOVE "Y" TO 𝔊-w250.
           MOVE "Y" TO 𝔍-w251.
           MOVE "Y" TO 𝔔-w252.
           MOVE "Y" TO 𝔖-w253.
           MOVE "Y" TO 𝔜-w254.
           MOVE "Y" TO 𝔞-w255.
           MOVE "Y" TO 𝔹-w256.
           MOVE "Y" TO 𝔻-w257.
           MOVE "Y" TO 𝔾-w258.
           MOVE "Y" TO 𝕀-w259.
           MOVE "Y" TO 𝕄-w260.
           MOVE "Y" TO 𝕆-w261.
           MOVE "Y" TO 𝕊-w262.
           MOVE "Y" TO 𝕐-w263.
           MOVE "Y" TO 𝕒-w264.
           MOVE "Y" TO 𝚥-w265.
           MOVE "Y" TO 𝚨-w266.
           MOVE "Y" TO 𝛀-w267.
           MOVE "Y" TO 𝛂-w268.
           MOVE "Y" TO 𝛚-w269.
           MOVE "Y" TO 𝛜-w270.
           MOVE "Y" TO 𝛺-w271.
           MOVE "Y" TO 𝛼-w272.
           MOVE "Y" TO 𝜔-w273.
           MOVE "Y" TO 𝜖-w274.
           MOVE "Y" TO 𝜴-w275.
           MOVE "Y" TO 𝜶-w276.
           MOVE "Y" TO 𝝎-w277.
           MOVE "Y" TO 𝝐-w278.
           MOVE "Y" TO 𝝮-w279.
           MOVE "Y" TO 𝝰-w280.
           MOVE "Y" TO 𝞈-w281.
           MOVE "Y" TO 𝞊-w282.
           MOVE "Y" TO 𝞨-w283.
           MOVE "Y" TO 𝞪-w284.
           MOVE "Y" TO 𝟂-w285.
           MOVE "Y" TO 𝟄-w286.
           MOVE "Y" TO 𝟋-w287.
           IF µ-w187 = "Y"
              AND ʹ-w188 = "Y"
              AND ˁ-w189 = "Y"
              AND ˆ-w190 = "Y"
              AND ˑ-w191 = "Y"
              AND ˬ-w192 = "Y"
              AND ˮ-w193 = "Y"
              AND ʹ-w194 = "Y"
              AND ـ-w195 = "Y"
              AND ᳩ-w196 = "Y"
              AND ᳬ-w197 = "Y"
              AND ᳮ-w198 = "Y"
              AND ᳳ-w199 = "Y"
              AND ᳵ-w200 = "Y"
              AND ᳶ-w201 = "Y"
              AND ᳺ-w202 = "Y"
              AND ℂ-w203 = "Y"
              AND ℇ-w204 = "Y"
              AND ℊ-w205 = "Y"
              AND ℓ-w206 = "Y"
              AND ℕ-w207 = "Y"
              AND ℘-w208 = "Y"
              AND ℝ-w209 = "Y"
              AND ℤ-w210 = "Y"
              AND ℨ-w211 = "Y"
              AND ℬ-w212 = "Y"
              AND ℱ-w213 = "Y"
              AND ℳ-w214 = "Y"
              AND ℹ-w215 = "Y"
              AND ℼ-w216 = "Y"
              AND ℿ-w217 = "Y"
              AND ⅅ-w218 = "Y"
              AND ⅉ-w219 = "Y"
              AND 〆-w220 = "Y"
              AND 〱-w221 = "Y"
              AND 〵-w222 = "Y"
              AND 〼-w223 = "Y"
              AND ー-w224 = "Y"
              AND ꜗ-w225 = "Y"
              AND ꜟ-w226 = "Y"
              AND ꞈ-w227 = "Y"
              AND ꧏ-w228 = "Y"
              AND ｰ-w229 = "Y"
              AND 𖿣-w230 = "Y"
              AND 𝐀-w231 = "Y"
              AND 𝑔-w232 = "Y"
              AND 𝑖-w233 = "Y"
              AND 𝒜-w234 = "Y"
              AND 𝒞-w235 = "Y"
              AND 𝒟-w236 = "Y"
              AND 𝒢-w237 = "Y"
              AND 𝒥-w238 = "Y"
              AND 𝒦-w239 = "Y"
              AND 𝒩-w240 = "Y"
              AND 𝒬-w241 = "Y"
              AND 𝒮-w242 = "Y"
              AND 𝒹-w243 = "Y"
              AND 𝒻-w244 = "Y"
              AND 𝒽-w245 = "Y"
              AND 𝓃-w246 = "Y"
              AND 𝓅-w247 = "Y"
              AND 𝔅-w248 = "Y"
              AND 𝔇-w249 = "Y"
              AND 𝔊-w250 = "Y"
              AND 𝔍-w251 = "Y"
              AND 𝔔-w252 = "Y"
              AND 𝔖-w253 = "Y"
              AND 𝔜-w254 = "Y"
              AND 𝔞-w255 = "Y"
              AND 𝔹-w256 = "Y"
              AND 𝔻-w257 = "Y"
              AND 𝔾-w258 = "Y"
              AND 𝕀-w259 = "Y"
              AND 𝕄-w260 = "Y"
              AND 𝕆-w261 = "Y"
              AND 𝕊-w262 = "Y"
              AND 𝕐-w263 = "Y"
              AND 𝕒-w264 = "Y"
              AND 𝚥-w265 = "Y"
              AND 𝚨-w266 = "Y"
              AND 𝛀-w267 = "Y"
              AND 𝛂-w268 = "Y"
              AND 𝛚-w269 = "Y"
              AND 𝛜-w270 = "Y"
              AND 𝛺-w271 = "Y"
              AND 𝛼-w272 = "Y"
              AND 𝜔-w273 = "Y"
              AND 𝜖-w274 = "Y"
              AND 𝜴-w275 = "Y"
              AND 𝜶-w276 = "Y"
              AND 𝝎-w277 = "Y"
              AND 𝝐-w278 = "Y"
              AND 𝝮-w279 = "Y"
              AND 𝝰-w280 = "Y"
              AND 𝞈-w281 = "Y"
              AND 𝞊-w282 = "Y"
              AND 𝞨-w283 = "Y"
              AND 𝞪-w284 = "Y"
              AND 𝟂-w285 = "Y"
              AND 𝟄-w286 = "Y"
              AND 𝟋-w287 = "Y"
              DISPLAY "Common" END-IF.
           MOVE "Y" TO Ϣ-w288.
           MOVE "Y" TO ϯ-w289.
           MOVE "Y" TO Ⲁ-w290.
           MOVE "Y" TO ⳤ-w291.
           MOVE "Y" TO Ⳬ-w292.
           MOVE "Y" TO ⳮ-w293.
           MOVE "Y" TO Ⳳ-w294.
           MOVE "Y" TO ⳳ-w295.
           IF Ϣ-w288 = "Y"
              AND ϯ-w289 = "Y"
              AND Ⲁ-w290 = "Y"
              AND ⳤ-w291 = "Y"
              AND Ⳬ-w292 = "Y"
              AND ⳮ-w293 = "Y"
              AND Ⳳ-w294 = "Y"
              AND ⳳ-w295 = "Y"
              DISPLAY "Coptic" END-IF.
           MOVE "Y" TO 𒀀-w296.
           MOVE "Y" TO 𒎙-w297.
           MOVE "Y" TO 𒐀-w298.
           MOVE "Y" TO 𒑮-w299.
           MOVE "Y" TO 𒒀-w300.
           MOVE "Y" TO 𒕃-w301.
           IF 𒀀-w296 = "Y"
              AND 𒎙-w297 = "Y"
              AND 𒐀-w298 = "Y"
              AND 𒑮-w299 = "Y"
              AND 𒒀-w300 = "Y"
              AND 𒕃-w301 = "Y"
              DISPLAY "Cuneiform" END-IF.
           MOVE "Y" TO 𐠀-w302.
           MOVE "Y" TO 𐠅-w303.
           MOVE "Y" TO 𐠈-w304.
           MOVE "Y" TO 𐠊-w305.
           MOVE "Y" TO 𐠵-w306.
           MOVE "Y" TO 𐠷-w307.
           MOVE "Y" TO 𐠸-w308.
           MOVE "Y" TO 𐠼-w309.
           MOVE "Y" TO 𐠿-w310.
           IF 𐠀-w302 = "Y"
              AND 𐠅-w303 = "Y"
              AND 𐠈-w304 = "Y"
              AND 𐠊-w305 = "Y"
              AND 𐠵-w306 = "Y"
              AND 𐠷-w307 = "Y"
              AND 𐠸-w308 = "Y"
              AND 𐠼-w309 = "Y"
              AND 𐠿-w310 = "Y"
              DISPLAY "Cypriot" END-IF.
           MOVE "Y" TO Ѐ-w311.
           MOVE "Y" TO ҁ-w312.
           MOVE "Y" TO Ҋ-w313.
           MOVE "Y" TO ԯ-w314.
           MOVE "Y" TO ᲀ-w315.
           MOVE "Y" TO ᲈ-w316.
           MOVE "Y" TO ᴫ-w317.
           MOVE "Y" TO ᵸ-w318.
           MOVE "Y" TO Ꙁ-w319.
           MOVE "Y" TO ꙮ-w320.
           MOVE "Y" TO ꙿ-w321.
           MOVE "Y" TO ꚝ-w322.
           IF Ѐ-w311 = "Y"
              AND ҁ-w312 = "Y"
              AND Ҋ-w313 = "Y"
              AND ԯ-w314 = "Y"
              AND ᲀ-w315 = "Y"
              AND ᲈ-w316 = "Y"
              AND ᴫ-w317 = "Y"
              AND ᵸ-w318 = "Y"
              AND Ꙁ-w319 = "Y"
              AND ꙮ-w320 = "Y"
              AND ꙿ-w321 = "Y"
              AND ꚝ-w322 = "Y"
              DISPLAY "Cyrillic" END-IF.
           MOVE "Y" TO 𐐀-w323.
           MOVE "Y" TO 𐑏-w324.
           IF 𐐀-w323 = "Y"
              AND 𐑏-w324 = "Y"
              DISPLAY "Deseret" END-IF.
           MOVE "Y" TO ऄ-w325.
           MOVE "Y" TO ह-w326.
           MOVE "Y" TO ऽ-w327.
           MOVE "Y" TO ॐ-w328.
           MOVE "Y" TO क़-w329.
           MOVE "Y" TO ॡ-w330.
           MOVE "Y" TO ॱ-w331.
           MOVE "Y" TO ॿ-w332.
           MOVE "Y" TO ꣲ-w333.
           MOVE "Y" TO ꣷ-w334.
           MOVE "Y" TO ꣻ-w335.
           MOVE "Y" TO ꣽ-w336.
           MOVE "Y" TO ꣾ-w337.
           IF ऄ-w325 = "Y"
              AND ह-w326 = "Y"
              AND ऽ-w327 = "Y"
              AND ॐ-w328 = "Y"
              AND क़-w329 = "Y"
              AND ॡ-w330 = "Y"
              AND ॱ-w331 = "Y"
              AND ॿ-w332 = "Y"
              AND ꣲ-w333 = "Y"
              AND ꣷ-w334 = "Y"
              AND ꣻ-w335 = "Y"
              AND ꣽ-w336 = "Y"
              AND ꣾ-w337 = "Y"
              DISPLAY "Devanagari" END-IF.
           MOVE "Y" TO 𑤀-w338.
           MOVE "Y" TO 𑤆-w339.
           MOVE "Y" TO 𑤉-w340.
           MOVE "Y" TO 𑤌-w341.
           MOVE "Y" TO 𑤓-w342.
           MOVE "Y" TO 𑤕-w343.
           MOVE "Y" TO 𑤖-w344.
           MOVE "Y" TO 𑤘-w345.
           MOVE "Y" TO 𑤯-w346.
           MOVE "Y" TO 𑤿-w347.
           MOVE "Y" TO 𑥁-w348.
           IF 𑤀-w338 = "Y"
              AND 𑤆-w339 = "Y"
              AND 𑤉-w340 = "Y"
              AND 𑤌-w341 = "Y"
              AND 𑤓-w342 = "Y"
              AND 𑤕-w343 = "Y"
              AND 𑤖-w344 = "Y"
              AND 𑤘-w345 = "Y"
              AND 𑤯-w346 = "Y"
              AND 𑤿-w347 = "Y"
              AND 𑥁-w348 = "Y"
              DISPLAY "Dives_Akuru" END-IF.
           MOVE "Y" TO 𑠀-w349.
           MOVE "Y" TO 𑠫-w350.
           IF 𑠀-w349 = "Y"
              AND 𑠫-w350 = "Y"
              DISPLAY "Dogra" END-IF.
           MOVE "Y" TO 𛰀-w351.
           MOVE "Y" TO 𛱪-w352.
           MOVE "Y" TO 𛱰-w353.
           MOVE "Y" TO 𛱼-w354.
           MOVE "Y" TO 𛲀-w355.
           MOVE "Y" TO 𛲈-w356.
           MOVE "Y" TO 𛲐-w357.
           MOVE "Y" TO 𛲙-w358.
           IF 𛰀-w351 = "Y"
              AND 𛱪-w352 = "Y"
              AND 𛱰-w353 = "Y"
              AND 𛱼-w354 = "Y"
              AND 𛲀-w355 = "Y"
              AND 𛲈-w356 = "Y"
              AND 𛲐-w357 = "Y"
              AND 𛲙-w358 = "Y"
              DISPLAY "Duployan" END-IF.
           MOVE "Y" TO 𓀀-w359.
           MOVE "Y" TO 𓐮-w360.
           IF 𓀀-w359 = "Y"
              AND 𓐮-w360 = "Y"
              DISPLAY "Egyptian_Hieroglyphs" END-IF.
           MOVE "Y" TO 𐔀-w361.
           MOVE "Y" TO 𐔧-w362.
           IF 𐔀-w361 = "Y"
              AND 𐔧-w362 = "Y"
              DISPLAY "Elbasan" END-IF.
           MOVE "Y" TO 𐿠-w363.
           MOVE "Y" TO 𐿶-w364.
           IF 𐿠-w363 = "Y"
              AND 𐿶-w364 = "Y"
              DISPLAY "Elymaic" END-IF.
           MOVE "Y" TO ሀ-w365.
           MOVE "Y" TO ቈ-w366.
           MOVE "Y" TO ቊ-w367.
           MOVE "Y" TO ቍ-w368.
           MOVE "Y" TO ቐ-w369.
           MOVE "Y" TO ቖ-w370.
           MOVE "Y" TO ቘ-w371.
           MOVE "Y" TO ቚ-w372.
           MOVE "Y" TO ቝ-w373.
           MOVE "Y" TO በ-w374.
           MOVE "Y" TO ኈ-w375.
           MOVE "Y" TO ኊ-w376.
           MOVE "Y" TO ኍ-w377.
           MOVE "Y" TO ነ-w378.
           MOVE "Y" TO ኰ-w379.
           MOVE "Y" TO ኲ-w380.
           MOVE "Y" TO ኵ-w381.
           MOVE "Y" TO ኸ-w382.
           MOVE "Y" TO ኾ-w383.
           MOVE "Y" TO ዀ-w384.
           MOVE "Y" TO ዂ-w385.
           MOVE "Y" TO ዅ-w386.
           MOVE "Y" TO ወ-w387.
           MOVE "Y" TO ዖ-w388.
           MOVE "Y" TO ዘ-w389.
           MOVE "Y" TO ጐ-w390.
           MOVE "Y" TO ጒ-w391.
           MOVE "Y" TO ጕ-w392.
           MOVE "Y" TO ጘ-w393.
           MOVE "Y" TO ፚ-w394.
           MOVE "Y" TO ᎀ-w395.
           MOVE "Y" TO ᎏ-w396.
           MOVE "Y" TO ⶀ-w397.
           MOVE "Y" TO ⶖ-w398.
           MOVE "Y" TO ⶠ-w399.
           MOVE "Y" TO ⶦ-w400.
           MOVE "Y" TO ⶨ-w401.
           MOVE "Y" TO ⶮ-w402.
           MOVE "Y" TO ⶰ-w403.
           MOVE "Y" TO ⶶ-w404.
           MOVE "Y" TO ⶸ-w405.
           MOVE "Y" TO ⶾ-w406.
           MOVE "Y" TO ⷀ-w407.
           MOVE "Y" TO ⷆ-w408.
           MOVE "Y" TO ⷈ-w409.
           MOVE "Y" TO ⷎ-w410.
           MOVE "Y" TO ⷐ-w411.
           MOVE "Y" TO ⷖ-w412.
           MOVE "Y" TO ⷘ-w413.
           MOVE "Y" TO ⷞ-w414.
           MOVE "Y" TO ꬁ-w415.
           MOVE "Y" TO ꬆ-w416.
           MOVE "Y" TO ꬉ-w417.
           MOVE "Y" TO ꬎ-w418.
           MOVE "Y" TO ꬑ-w419.
           MOVE "Y" TO ꬖ-w420.
           MOVE "Y" TO ꬠ-w421.
           MOVE "Y" TO ꬦ-w422.
           MOVE "Y" TO ꬨ-w423.
           MOVE "Y" TO ꬮ-w424.
           IF ሀ-w365 = "Y"
              AND ቈ-w366 = "Y"
              AND ቊ-w367 = "Y"
              AND ቍ-w368 = "Y"
              AND ቐ-w369 = "Y"
              AND ቖ-w370 = "Y"
              AND ቘ-w371 = "Y"
              AND ቚ-w372 = "Y"
              AND ቝ-w373 = "Y"
              AND በ-w374 = "Y"
              AND ኈ-w375 = "Y"
              AND ኊ-w376 = "Y"
              AND ኍ-w377 = "Y"
              AND ነ-w378 = "Y"
              AND ኰ-w379 = "Y"
              AND ኲ-w380 = "Y"
              AND ኵ-w381 = "Y"
              AND ኸ-w382 = "Y"
              AND ኾ-w383 = "Y"
              AND ዀ-w384 = "Y"
              AND ዂ-w385 = "Y"
              AND ዅ-w386 = "Y"
              AND ወ-w387 = "Y"
              AND ዖ-w388 = "Y"
              AND ዘ-w389 = "Y"
              AND ጐ-w390 = "Y"
              AND ጒ-w391 = "Y"
              AND ጕ-w392 = "Y"
              AND ጘ-w393 = "Y"
              AND ፚ-w394 = "Y"
              AND ᎀ-w395 = "Y"
              AND ᎏ-w396 = "Y"
              AND ⶀ-w397 = "Y"
              AND ⶖ-w398 = "Y"
              AND ⶠ-w399 = "Y"
              AND ⶦ-w400 = "Y"
              AND ⶨ-w401 = "Y"
              AND ⶮ-w402 = "Y"
              AND ⶰ-w403 = "Y"
              AND ⶶ-w404 = "Y"
              AND ⶸ-w405 = "Y"
              AND ⶾ-w406 = "Y"
              AND ⷀ-w407 = "Y"
              AND ⷆ-w408 = "Y"
              AND ⷈ-w409 = "Y"
              AND ⷎ-w410 = "Y"
              AND ⷐ-w411 = "Y"
              AND ⷖ-w412 = "Y"
              AND ⷘ-w413 = "Y"
              AND ⷞ-w414 = "Y"
              AND ꬁ-w415 = "Y"
              AND ꬆ-w416 = "Y"
              AND ꬉ-w417 = "Y"
              AND ꬎ-w418 = "Y"
              AND ꬑ-w419 = "Y"
              AND ꬖ-w420 = "Y"
              AND ꬠ-w421 = "Y"
              AND ꬦ-w422 = "Y"
              AND ꬨ-w423 = "Y"
              AND ꬮ-w424 = "Y"
              DISPLAY "Ethiopic" END-IF.
           MOVE "Y" TO Ⴀ-w425.
           MOVE "Y" TO Ⴥ-w426.
           MOVE "Y" TO Ⴧ-w427.
           MOVE "Y" TO Ⴭ-w428.
           MOVE "Y" TO ა-w429.
           MOVE "Y" TO ჺ-w430.
           MOVE "Y" TO ჼ-w431.
           MOVE "Y" TO ჿ-w432.
           MOVE "Y" TO Ა-w433.
           MOVE "Y" TO Ჺ-w434.
           MOVE "Y" TO Ჽ-w435.
           MOVE "Y" TO Ჿ-w436.
           MOVE "Y" TO ⴀ-w437.
           MOVE "Y" TO ⴥ-w438.
           MOVE "Y" TO ⴧ-w439.
           MOVE "Y" TO ⴭ-w440.
           IF Ⴀ-w425 = "Y"
              AND Ⴥ-w426 = "Y"
              AND Ⴧ-w427 = "Y"
              AND Ⴭ-w428 = "Y"
              AND ა-w429 = "Y"
              AND ჺ-w430 = "Y"
              AND ჼ-w431 = "Y"
              AND ჿ-w432 = "Y"
              AND Ა-w433 = "Y"
              AND Ჺ-w434 = "Y"
              AND Ჽ-w435 = "Y"
              AND Ჿ-w436 = "Y"
              AND ⴀ-w437 = "Y"
              AND ⴥ-w438 = "Y"
              AND ⴧ-w439 = "Y"
              AND ⴭ-w440 = "Y"
              DISPLAY "Georgian" END-IF.
           MOVE "Y" TO Ⰰ-w441.
           MOVE "Y" TO Ⱞ-w442.
           MOVE "Y" TO ⰰ-w443.
           MOVE "Y" TO ⱞ-w444.
           IF Ⰰ-w441 = "Y"
              AND Ⱞ-w442 = "Y"
              AND ⰰ-w443 = "Y"
              AND ⱞ-w444 = "Y"
              DISPLAY "Glagolitic" END-IF.
           MOVE "Y" TO 𐌰-w445.
           MOVE "Y" TO 𐍊-w446.
           IF 𐌰-w445 = "Y"
              AND 𐍊-w446 = "Y"
              DISPLAY "Gothic" END-IF.
           MOVE "Y" TO 𑌅-w447.
           MOVE "Y" TO 𑌌-w448.
           MOVE "Y" TO 𑌏-w449.
           MOVE "Y" TO 𑌐-w450.
           MOVE "Y" TO 𑌓-w451.
           MOVE "Y" TO 𑌨-w452.
           MOVE "Y" TO 𑌪-w453.
           MOVE "Y" TO 𑌰-w454.
           MOVE "Y" TO 𑌲-w455.
           MOVE "Y" TO 𑌳-w456.
           MOVE "Y" TO 𑌵-w457.
           MOVE "Y" TO 𑌹-w458.
           MOVE "Y" TO 𑌽-w459.
           MOVE "Y" TO 𑍐-w460.
           MOVE "Y" TO 𑍝-w461.
           MOVE "Y" TO 𑍡-w462.
           IF 𑌅-w447 = "Y"
              AND 𑌌-w448 = "Y"
              AND 𑌏-w449 = "Y"
              AND 𑌐-w450 = "Y"
              AND 𑌓-w451 = "Y"
              AND 𑌨-w452 = "Y"
              AND 𑌪-w453 = "Y"
              AND 𑌰-w454 = "Y"
              AND 𑌲-w455 = "Y"
              AND 𑌳-w456 = "Y"
              AND 𑌵-w457 = "Y"
              AND 𑌹-w458 = "Y"
              AND 𑌽-w459 = "Y"
              AND 𑍐-w460 = "Y"
              AND 𑍝-w461 = "Y"
              AND 𑍡-w462 = "Y"
              DISPLAY "Grantha" END-IF.
           MOVE "Y" TO Ͱ-w463.
           MOVE "Y" TO ͳ-w464.
           MOVE "Y" TO Ͷ-w465.
           MOVE "Y" TO ͷ-w466.
           MOVE "Y" TO ͻ-w467.
           MOVE "Y" TO ͽ-w468.
           MOVE "Y" TO Ϳ-w469.
           MOVE "Y" TO Ά-w470.
           MOVE "Y" TO Έ-w471.
           MOVE "Y" TO Ί-w472.
           MOVE "Y" TO Ό-w473.
           MOVE "Y" TO Ύ-w474.
           MOVE "Y" TO Ρ-w475.
           MOVE "Y" TO Σ-w476.
           MOVE "Y" TO ϡ-w477.
           MOVE "Y" TO ϰ-w478.
           MOVE "Y" TO ϵ-w479.
           MOVE "Y" TO Ϸ-w480.
           MOVE "Y" TO Ͽ-w481.
           MOVE "Y" TO ᴦ-w482.
           MOVE "Y" TO ᴪ-w483.
           MOVE "Y" TO ᵝ-w484.
           MOVE "Y" TO ᵡ-w485.
           MOVE "Y" TO ᵦ-w486.
           MOVE "Y" TO ᵪ-w487.
           MOVE "Y" TO ᶿ-w488.
           MOVE "Y" TO ἀ-w489.
           MOVE "Y" TO ἕ-w490.
           MOVE "Y" TO Ἐ-w491.
           MOVE "Y" TO Ἕ-w492.
           MOVE "Y" TO ἠ-w493.
           MOVE "Y" TO ὅ-w494.
           MOVE "Y" TO Ὀ-w495.
           MOVE "Y" TO Ὅ-w496.
           MOVE "Y" TO ὐ-w497.
           MOVE "Y" TO ὗ-w498.
           MOVE "Y" TO Ὑ-w499.
           MOVE "Y" TO Ὓ-w500.
           MOVE "Y" TO Ὕ-w501.
           MOVE "Y" TO Ὗ-w502.
           MOVE "Y" TO ώ-w503.
           MOVE "Y" TO ᾀ-w504.
           MOVE "Y" TO ᾴ-w505.
           MOVE "Y" TO ᾶ-w506.
           MOVE "Y" TO ᾼ-w507.
           MOVE "Y" TO ι-w508.
           MOVE "Y" TO ῂ-w509.
           MOVE "Y" TO ῄ-w510.
           MOVE "Y" TO ῆ-w511.
           MOVE "Y" TO ῌ-w512.
           MOVE "Y" TO ῐ-w513.
           MOVE "Y" TO ΐ-w514.
           MOVE "Y" TO ῖ-w515.
           MOVE "Y" TO Ί-w516.
           MOVE "Y" TO ῠ-w517.
           MOVE "Y" TO Ῥ-w518.
           MOVE "Y" TO ῲ-w519.
           MOVE "Y" TO ῴ-w520.
           MOVE "Y" TO ῶ-w521.
           MOVE "Y" TO ῼ-w522.
           MOVE "Y" TO Ω-w523.
           MOVE "Y" TO ꭥ-w524.
           MOVE "Y" TO 𐅀-w525.
           MOVE "Y" TO 𐅴-w526.
           IF Ͱ-w463 = "Y"
              AND ͳ-w464 = "Y"
              AND Ͷ-w465 = "Y"
              AND ͷ-w466 = "Y"
              AND ͻ-w467 = "Y"
              AND ͽ-w468 = "Y"
              AND Ϳ-w469 = "Y"
              AND Ά-w470 = "Y"
              AND Έ-w471 = "Y"
              AND Ί-w472 = "Y"
              AND Ό-w473 = "Y"
              AND Ύ-w474 = "Y"
              AND Ρ-w475 = "Y"
              AND Σ-w476 = "Y"
              AND ϡ-w477 = "Y"
              AND ϰ-w478 = "Y"
              AND ϵ-w479 = "Y"
              AND Ϸ-w480 = "Y"
              AND Ͽ-w481 = "Y"
              AND ᴦ-w482 = "Y"
              AND ᴪ-w483 = "Y"
              AND ᵝ-w484 = "Y"
              AND ᵡ-w485 = "Y"
              AND ᵦ-w486 = "Y"
              AND ᵪ-w487 = "Y"
              AND ᶿ-w488 = "Y"
              AND ἀ-w489 = "Y"
              AND ἕ-w490 = "Y"
              AND Ἐ-w491 = "Y"
              AND Ἕ-w492 = "Y"
              AND ἠ-w493 = "Y"
              AND ὅ-w494 = "Y"
              AND Ὀ-w495 = "Y"
              AND Ὅ-w496 = "Y"
              AND ὐ-w497 = "Y"
              AND ὗ-w498 = "Y"
              AND Ὑ-w499 = "Y"
              AND Ὓ-w500 = "Y"
              AND Ὕ-w501 = "Y"
              AND Ὗ-w502 = "Y"
              AND ώ-w503 = "Y"
              AND ᾀ-w504 = "Y"
              AND ᾴ-w505 = "Y"
              AND ᾶ-w506 = "Y"
              AND ᾼ-w507 = "Y"
              AND ι-w508 = "Y"
              AND ῂ-w509 = "Y"
              AND ῄ-w510 = "Y"
              AND ῆ-w511 = "Y"
              AND ῌ-w512 = "Y"
              AND ῐ-w513 = "Y"
              AND ΐ-w514 = "Y"
              AND ῖ-w515 = "Y"
              AND Ί-w516 = "Y"
              AND ῠ-w517 = "Y"
              AND Ῥ-w518 = "Y"
              AND ῲ-w519 = "Y"
              AND ῴ-w520 = "Y"
              AND ῶ-w521 = "Y"
              AND ῼ-w522 = "Y"
              AND Ω-w523 = "Y"
              AND ꭥ-w524 = "Y"
              AND 𐅀-w525 = "Y"
              AND 𐅴-w526 = "Y"
              DISPLAY "Greek" END-IF.
           MOVE "Y" TO અ-w527.
           MOVE "Y" TO ઍ-w528.
           MOVE "Y" TO એ-w529.
           MOVE "Y" TO ઑ-w530.
           MOVE "Y" TO ઓ-w531.
           MOVE "Y" TO ન-w532.
           MOVE "Y" TO પ-w533.
           MOVE "Y" TO ર-w534.
           MOVE "Y" TO લ-w535.
           MOVE "Y" TO ળ-w536.
           MOVE "Y" TO વ-w537.
           MOVE "Y" TO હ-w538.
           MOVE "Y" TO ઽ-w539.
           MOVE "Y" TO ૐ-w540.
           MOVE "Y" TO ૠ-w541.
           MOVE "Y" TO ૡ-w542.
           MOVE "Y" TO ૹ-w543.
           IF અ-w527 = "Y"
              AND ઍ-w528 = "Y"
              AND એ-w529 = "Y"
              AND ઑ-w530 = "Y"
              AND ઓ-w531 = "Y"
              AND ન-w532 = "Y"
              AND પ-w533 = "Y"
              AND ર-w534 = "Y"
              AND લ-w535 = "Y"
              AND ળ-w536 = "Y"
              AND વ-w537 = "Y"
              AND હ-w538 = "Y"
              AND ઽ-w539 = "Y"
              AND ૐ-w540 = "Y"
              AND ૠ-w541 = "Y"
              AND ૡ-w542 = "Y"
              AND ૹ-w543 = "Y"
              DISPLAY "Gujarati" END-IF.
           MOVE "Y" TO 𑵠-w544.
           MOVE "Y" TO 𑵥-w545.
           MOVE "Y" TO 𑵧-w546.
           MOVE "Y" TO 𑵨-w547.
           MOVE "Y" TO 𑵪-w548.
           MOVE "Y" TO 𑶉-w549.
           MOVE "Y" TO 𑶘-w550.
           IF 𑵠-w544 = "Y"
              AND 𑵥-w545 = "Y"
              AND 𑵧-w546 = "Y"
              AND 𑵨-w547 = "Y"
              AND 𑵪-w548 = "Y"
              AND 𑶉-w549 = "Y"
              AND 𑶘-w550 = "Y"
              DISPLAY "Gunjala_Gondi" END-IF.
           MOVE "Y" TO ਅ-w551.
           MOVE "Y" TO ਊ-w552.
           MOVE "Y" TO ਏ-w553.
           MOVE "Y" TO ਐ-w554.
           MOVE "Y" TO ਓ-w555.
           MOVE "Y" TO ਨ-w556.
           MOVE "Y" TO ਪ-w557.
           MOVE "Y" TO ਰ-w558.
           MOVE "Y" TO ਲ-w559.
           MOVE "Y" TO ਲ਼-w560.
           MOVE "Y" TO ਵ-w561.
           MOVE "Y" TO ਸ਼-w562.
           MOVE "Y" TO ਸ-w563.
           MOVE "Y" TO ਹ-w564.
           MOVE "Y" TO ਖ਼-w565.
           MOVE "Y" TO ੜ-w566.
           MOVE "Y" TO ਫ਼-w567.
           MOVE "Y" TO ੲ-w568.
           MOVE "Y" TO ੴ-w569.
           IF ਅ-w551 = "Y"
              AND ਊ-w552 = "Y"
              AND ਏ-w553 = "Y"
              AND ਐ-w554 = "Y"
              AND ਓ-w555 = "Y"
              AND ਨ-w556 = "Y"
              AND ਪ-w557 = "Y"
              AND ਰ-w558 = "Y"
              AND ਲ-w559 = "Y"
              AND ਲ਼-w560 = "Y"
              AND ਵ-w561 = "Y"
              AND ਸ਼-w562 = "Y"
              AND ਸ-w563 = "Y"
              AND ਹ-w564 = "Y"
              AND ਖ਼-w565 = "Y"
              AND ੜ-w566 = "Y"
              AND ਫ਼-w567 = "Y"
              AND ੲ-w568 = "Y"
              AND ੴ-w569 = "Y"
              DISPLAY "Gurmukhi" END-IF.
           MOVE "Y" TO 々-w570.
           MOVE "Y" TO 〇-w571.
           MOVE "Y" TO 〡-w572.
           MOVE "Y" TO 〩-w573.
           MOVE "Y" TO 〸-w574.
           MOVE "Y" TO 〻-w575.
           MOVE "Y" TO 㐀-w576.
           MOVE "Y" TO 䶿-w577.
           MOVE "Y" TO 一-w578.
           MOVE "Y" TO 鿼-w579.
           MOVE "Y" TO 豈-w580.
           MOVE "Y" TO 舘-w581.
           MOVE "Y" TO 並-w582.
           MOVE "Y" TO 龎-w583.
           MOVE "Y" TO 𠀀-w584.
           MOVE "Y" TO 𪛝-w585.
           MOVE "Y" TO 𪜀-w586.
           MOVE "Y" TO 𫜴-w587.
           MOVE "Y" TO 𫝀-w588.
           MOVE "Y" TO 𫠝-w589.
           MOVE "Y" TO 𫠠-w590.
           MOVE "Y" TO 𬺡-w591.
           MOVE "Y" TO 𬺰-w592.
           MOVE "Y" TO 𮯠-w593.
           MOVE "Y" TO 丽-w594.
           MOVE "Y" TO 𪘀-w595.
           MOVE "Y" TO 𰀀-w596.
           MOVE "Y" TO 𱍊-w597.
           IF 々-w570 = "Y"
              AND 〇-w571 = "Y"
              AND 〡-w572 = "Y"
              AND 〩-w573 = "Y"
              AND 〸-w574 = "Y"
              AND 〻-w575 = "Y"
              AND 㐀-w576 = "Y"
              AND 䶿-w577 = "Y"
              AND 一-w578 = "Y"
              AND 鿼-w579 = "Y"
              AND 豈-w580 = "Y"
              AND 舘-w581 = "Y"
              AND 並-w582 = "Y"
              AND 龎-w583 = "Y"
              AND 𠀀-w584 = "Y"
              AND 𪛝-w585 = "Y"
              AND 𪜀-w586 = "Y"
              AND 𫜴-w587 = "Y"
              AND 𫝀-w588 = "Y"
              AND 𫠝-w589 = "Y"
              AND 𫠠-w590 = "Y"
              AND 𬺡-w591 = "Y"
              AND 𬺰-w592 = "Y"
              AND 𮯠-w593 = "Y"
              AND 丽-w594 = "Y"
              AND 𪘀-w595 = "Y"
              AND 𰀀-w596 = "Y"
              AND 𱍊-w597 = "Y"
              DISPLAY "Han" END-IF.
           MOVE "Y" TO ᄀ-w598.
           MOVE "Y" TO ᇿ-w599.
           MOVE "Y" TO ㄱ-w600.
           MOVE "Y" TO ㆎ-w601.
           MOVE "Y" TO ꥠ-w602.
           MOVE "Y" TO ꥼ-w603.
           MOVE "Y" TO 가-w604.
           MOVE "Y" TO 힣-w605.
           MOVE "Y" TO ힰ-w606.
           MOVE "Y" TO ퟆ-w607.
           MOVE "Y" TO ퟋ-w608.
           MOVE "Y" TO ퟻ-w609.
           MOVE "Y" TO ﾠ-w610.
           MOVE "Y" TO ﾾ-w611.
           MOVE "Y" TO ￂ-w612.
           MOVE "Y" TO ￇ-w613.
           MOVE "Y" TO ￊ-w614.
           MOVE "Y" TO ￏ-w615.
           MOVE "Y" TO ￒ-w616.
           MOVE "Y" TO ￗ-w617.
           MOVE "Y" TO ￚ-w618.
           MOVE "Y" TO ￜ-w619.
           IF ᄀ-w598 = "Y"
              AND ᇿ-w599 = "Y"
              AND ㄱ-w600 = "Y"
              AND ㆎ-w601 = "Y"
              AND ꥠ-w602 = "Y"
              AND ꥼ-w603 = "Y"
              AND 가-w604 = "Y"
              AND 힣-w605 = "Y"
              AND ힰ-w606 = "Y"
              AND ퟆ-w607 = "Y"
              AND ퟋ-w608 = "Y"
              AND ퟻ-w609 = "Y"
              AND ﾠ-w610 = "Y"
              AND ﾾ-w611 = "Y"
              AND ￂ-w612 = "Y"
              AND ￇ-w613 = "Y"
              AND ￊ-w614 = "Y"
              AND ￏ-w615 = "Y"
              AND ￒ-w616 = "Y"
              AND ￗ-w617 = "Y"
              AND ￚ-w618 = "Y"
              AND ￜ-w619 = "Y"
              DISPLAY "Hangul" END-IF.
           MOVE "Y" TO 𐴀-w620.
           MOVE "Y" TO 𐴣-w621.
           IF 𐴀-w620 = "Y"
              AND 𐴣-w621 = "Y"
              DISPLAY "Hanifi_Rohingya" END-IF.
           MOVE "Y" TO ᜠ-w622.
           MOVE "Y" TO ᜱ-w623.
           IF ᜠ-w622 = "Y"
              AND ᜱ-w623 = "Y"
              DISPLAY "Hanunoo" END-IF.
           MOVE "Y" TO 𐣠-w624.
           MOVE "Y" TO 𐣲-w625.
           MOVE "Y" TO 𐣴-w626.
           MOVE "Y" TO 𐣵-w627.
           IF 𐣠-w624 = "Y"
              AND 𐣲-w625 = "Y"
              AND 𐣴-w626 = "Y"
              AND 𐣵-w627 = "Y"
              DISPLAY "Hatran" END-IF.
           MOVE "Y" TO א-w628.
           MOVE "Y" TO ת-w629.
           MOVE "Y" TO ׯ-w630.
           MOVE "Y" TO ײ-w631.
           MOVE "Y" TO יִ-w632.
           MOVE "Y" TO ײַ-w633.
           MOVE "Y" TO ﬨ-w634.
           MOVE "Y" TO שׁ-w635.
           MOVE "Y" TO זּ-w636.
           MOVE "Y" TO טּ-w637.
           MOVE "Y" TO לּ-w638.
           MOVE "Y" TO מּ-w639.
           MOVE "Y" TO נּ-w640.
           MOVE "Y" TO סּ-w641.
           MOVE "Y" TO ףּ-w642.
           MOVE "Y" TO פּ-w643.
           MOVE "Y" TO צּ-w644.
           MOVE "Y" TO ﭏ-w645.
           IF א-w628 = "Y"
              AND ת-w629 = "Y"
              AND ׯ-w630 = "Y"
              AND ײ-w631 = "Y"
              AND יִ-w632 = "Y"
              AND ײַ-w633 = "Y"
              AND ﬨ-w634 = "Y"
              AND שׁ-w635 = "Y"
              AND זּ-w636 = "Y"
              AND טּ-w637 = "Y"
              AND לּ-w638 = "Y"
              AND מּ-w639 = "Y"
              AND נּ-w640 = "Y"
              AND סּ-w641 = "Y"
              AND ףּ-w642 = "Y"
              AND פּ-w643 = "Y"
              AND צּ-w644 = "Y"
              AND ﭏ-w645 = "Y"
              DISPLAY "Hebrew" END-IF.
           MOVE "Y" TO ぁ-w646.
           MOVE "Y" TO ゖ-w647.
           MOVE "Y" TO ゝ-w648.
           MOVE "Y" TO ゟ-w649.
           MOVE "Y" TO 𛀁-w650.
           MOVE "Y" TO 𛄞-w651.
           MOVE "Y" TO 𛅐-w652.
           MOVE "Y" TO 𛅒-w653.
           IF ぁ-w646 = "Y"
              AND ゖ-w647 = "Y"
              AND ゝ-w648 = "Y"
              AND ゟ-w649 = "Y"
              AND 𛀁-w650 = "Y"
              AND 𛄞-w651 = "Y"
              AND 𛅐-w652 = "Y"
              AND 𛅒-w653 = "Y"
              DISPLAY "Hiragana" END-IF.
           MOVE "Y" TO 𐡀-w654.
           MOVE "Y" TO 𐡕-w655.
           IF 𐡀-w654 = "Y"
              AND 𐡕-w655 = "Y"
              DISPLAY "Imperial_Aramaic" END-IF.
           MOVE "Y" TO 𐭠-w656.
           MOVE "Y" TO 𐭲-w657.
           IF 𐭠-w656 = "Y"
              AND 𐭲-w657 = "Y"
              DISPLAY "Inscriptional_Pahlavi" END-IF.
           MOVE "Y" TO 𐭀-w658.
           MOVE "Y" TO 𐭕-w659.
           IF 𐭀-w658 = "Y"
              AND 𐭕-w659 = "Y"
              DISPLAY "Inscriptional_Parthian" END-IF.
           MOVE "Y" TO ꦄ-w660.
           MOVE "Y" TO ꦲ-w661.
           IF ꦄ-w660 = "Y"
              AND ꦲ-w661 = "Y"
              DISPLAY "Javanese" END-IF.
           MOVE "Y" TO 𑂃-w662.
           MOVE "Y" TO 𑂯-w663.
           IF 𑂃-w662 = "Y"
              AND 𑂯-w663 = "Y"
              DISPLAY "Kaithi" END-IF.
           MOVE "Y" TO ಀ-w664.
           MOVE "Y" TO ಅ-w665.
           MOVE "Y" TO ಌ-w666.
           MOVE "Y" TO ಎ-w667.
           MOVE "Y" TO ಐ-w668.
           MOVE "Y" TO ಒ-w669.
           MOVE "Y" TO ನ-w670.
           MOVE "Y" TO ಪ-w671.
           MOVE "Y" TO ಳ-w672.
           MOVE "Y" TO ವ-w673.
           MOVE "Y" TO ಹ-w674.
           MOVE "Y" TO ಽ-w675.
           MOVE "Y" TO ೞ-w676.
           MOVE "Y" TO ೠ-w677.
           MOVE "Y" TO ೡ-w678.
           MOVE "Y" TO ೱ-w679.
           MOVE "Y" TO ೲ-w680.
           IF ಀ-w664 = "Y"
              AND ಅ-w665 = "Y"
              AND ಌ-w666 = "Y"
              AND ಎ-w667 = "Y"
              AND ಐ-w668 = "Y"
              AND ಒ-w669 = "Y"
              AND ನ-w670 = "Y"
              AND ಪ-w671 = "Y"
              AND ಳ-w672 = "Y"
              AND ವ-w673 = "Y"
              AND ಹ-w674 = "Y"
              AND ಽ-w675 = "Y"
              AND ೞ-w676 = "Y"
              AND ೠ-w677 = "Y"
              AND ೡ-w678 = "Y"
              AND ೱ-w679 = "Y"
              AND ೲ-w680 = "Y"
              DISPLAY "Kannada" END-IF.
           MOVE "Y" TO ァ-w681.
           MOVE "Y" TO ヺ-w682.
           MOVE "Y" TO ヽ-w683.
           MOVE "Y" TO ヿ-w684.
           MOVE "Y" TO ㇰ-w685.
           MOVE "Y" TO ㇿ-w686.
           MOVE "Y" TO ｦ-w687.
           MOVE "Y" TO ｯ-w688.
           MOVE "Y" TO ｱ-w689.
           MOVE "Y" TO ﾝ-w690.
           MOVE "Y" TO 𛀀-w691.
           MOVE "Y" TO 𛅤-w692.
           MOVE "Y" TO 𛅧-w693.
           IF ァ-w681 = "Y"
              AND ヺ-w682 = "Y"
              AND ヽ-w683 = "Y"
              AND ヿ-w684 = "Y"
              AND ㇰ-w685 = "Y"
              AND ㇿ-w686 = "Y"
              AND ｦ-w687 = "Y"
              AND ｯ-w688 = "Y"
              AND ｱ-w689 = "Y"
              AND ﾝ-w690 = "Y"
              AND 𛀀-w691 = "Y"
              AND 𛅤-w692 = "Y"
              AND 𛅧-w693 = "Y"
              DISPLAY "Katakana" END-IF.
           MOVE "Y" TO ꤊ-w694.
           MOVE "Y" TO ꤥ-w695.
           IF ꤊ-w694 = "Y"
              AND ꤥ-w695 = "Y"
              DISPLAY "Kayah_Li" END-IF.
           MOVE "Y" TO 𐨀-w696.
           MOVE "Y" TO 𐨐-w697.
           MOVE "Y" TO 𐨓-w698.
           MOVE "Y" TO 𐨕-w699.
           MOVE "Y" TO 𐨗-w700.
           MOVE "Y" TO 𐨙-w701.
           MOVE "Y" TO 𐨵-w702.
           IF 𐨀-w696 = "Y"
              AND 𐨐-w697 = "Y"
              AND 𐨓-w698 = "Y"
              AND 𐨕-w699 = "Y"
              AND 𐨗-w700 = "Y"
              AND 𐨙-w701 = "Y"
              AND 𐨵-w702 = "Y"
              DISPLAY "Kharoshthi" END-IF.
           MOVE "Y" TO 𘬀-w703.
           MOVE "Y" TO 𘳕-w704.
           IF 𘬀-w703 = "Y"
              AND 𘳕-w704 = "Y"
              DISPLAY "Khitan_Small_Script" END-IF.
           MOVE "Y" TO ក-w705.
           MOVE "Y" TO ឳ-w706.
           MOVE "Y" TO ៗ-w707.
           MOVE "Y" TO ៜ-w708.
           IF ក-w705 = "Y"
              AND ឳ-w706 = "Y"
              AND ៗ-w707 = "Y"
              AND ៜ-w708 = "Y"
              DISPLAY "Khmer" END-IF.
           MOVE "Y" TO 𑈀-w709.
           MOVE "Y" TO 𑈑-w710.
           MOVE "Y" TO 𑈓-w711.
           MOVE "Y" TO 𑈫-w712.
           IF 𑈀-w709 = "Y"
              AND 𑈑-w710 = "Y"
              AND 𑈓-w711 = "Y"
              AND 𑈫-w712 = "Y"
              DISPLAY "Khojki" END-IF.
           MOVE "Y" TO 𑊰-w713.
           MOVE "Y" TO 𑋞-w714.
           IF 𑊰-w713 = "Y"
              AND 𑋞-w714 = "Y"
              DISPLAY "Khudawadi" END-IF.
           MOVE "Y" TO ກ-w715.
           MOVE "Y" TO ຂ-w716.
           MOVE "Y" TO ຄ-w717.
           MOVE "Y" TO ຆ-w718.
           MOVE "Y" TO ຊ-w719.
           MOVE "Y" TO ຌ-w720.
           MOVE "Y" TO ຣ-w721.
           MOVE "Y" TO ລ-w722.
           MOVE "Y" TO ວ-w723.
           MOVE "Y" TO ະ-w724.
           MOVE "Y" TO າ-w725.
           MOVE "Y" TO ຽ-w726.
           MOVE "Y" TO ເ-w727.
           MOVE "Y" TO ໄ-w728.
           MOVE "Y" TO ໆ-w729.
           MOVE "Y" TO ໜ-w730.
           MOVE "Y" TO ໟ-w731.
           IF ກ-w715 = "Y"
              AND ຂ-w716 = "Y"
              AND ຄ-w717 = "Y"
              AND ຆ-w718 = "Y"
              AND ຊ-w719 = "Y"
              AND ຌ-w720 = "Y"
              AND ຣ-w721 = "Y"
              AND ລ-w722 = "Y"
              AND ວ-w723 = "Y"
              AND ະ-w724 = "Y"
              AND າ-w725 = "Y"
              AND ຽ-w726 = "Y"
              AND ເ-w727 = "Y"
              AND ໄ-w728 = "Y"
              AND ໆ-w729 = "Y"
              AND ໜ-w730 = "Y"
              AND ໟ-w731 = "Y"
              DISPLAY "Lao" END-IF.
           MOVE "Y" TO A-w732.
           MOVE "Y" TO Z-w733.
           MOVE "Y" TO a-w734.
           MOVE "Y" TO z-w735.
           MOVE "Y" TO ª-w736.
           MOVE "Y" TO º-w737.
           MOVE "Y" TO À-w738.
           MOVE "Y" TO Ö-w739.
           MOVE "Y" TO Ø-w740.
           MOVE "Y" TO ö-w741.
           MOVE "Y" TO ø-w742.
           MOVE "Y" TO ʸ-w743.
           MOVE "Y" TO ˠ-w744.
           MOVE "Y" TO ˤ-w745.
           MOVE "Y" TO ᴀ-w746.
           MOVE "Y" TO ᴥ-w747.
           MOVE "Y" TO ᴬ-w748.
           MOVE "Y" TO ᵜ-w749.
           MOVE "Y" TO ᵢ-w750.
           MOVE "Y" TO ᵥ-w751.
           MOVE "Y" TO ᵫ-w752.
           MOVE "Y" TO ᵷ-w753.
           MOVE "Y" TO ᵹ-w754.
           MOVE "Y" TO ᶾ-w755.
           MOVE "Y" TO Ḁ-w756.
           MOVE "Y" TO ỿ-w757.
           MOVE "Y" TO ⁱ-w758.
           MOVE "Y" TO ⁿ-w759.
           MOVE "Y" TO ₐ-w760.
           MOVE "Y" TO ₜ-w761.
           MOVE "Y" TO K-w762.
           MOVE "Y" TO Å-w763.
           MOVE "Y" TO Ⅎ-w764.
           MOVE "Y" TO ⅎ-w765.
           MOVE "Y" TO Ⅰ-w766.
           MOVE "Y" TO ↈ-w767.
           MOVE "Y" TO Ⱡ-w768.
           MOVE "Y" TO Ɀ-w769.
           MOVE "Y" TO Ꜣ-w770.
           MOVE "Y" TO ꞇ-w771.
           MOVE "Y" TO Ꞌ-w772.
           MOVE "Y" TO ꞿ-w773.
           MOVE "Y" TO Ꟃ-w774.
           MOVE "Y" TO ꟊ-w775.
           MOVE "Y" TO Ꟶ-w776.
           MOVE "Y" TO ꟿ-w777.
           MOVE "Y" TO ꬰ-w778.
           MOVE "Y" TO ꭚ-w779.
           MOVE "Y" TO ꭜ-w780.
           MOVE "Y" TO ꭤ-w781.
           MOVE "Y" TO ꭦ-w782.
           MOVE "Y" TO ꭩ-w783.
           MOVE "Y" TO ﬀ-w784.
           MOVE "Y" TO ﬆ-w785.
           MOVE "Y" TO Ａ-w786.
           MOVE "Y" TO Ｚ-w787.
           MOVE "Y" TO ａ-w788.
           MOVE "Y" TO ｚ-w789.
           IF A-w732 = "Y"
              AND Z-w733 = "Y"
              AND a-w734 = "Y"
              AND z-w735 = "Y"
              AND ª-w736 = "Y"
              AND º-w737 = "Y"
              AND À-w738 = "Y"
              AND Ö-w739 = "Y"
              AND Ø-w740 = "Y"
              AND ö-w741 = "Y"
              AND ø-w742 = "Y"
              AND ʸ-w743 = "Y"
              AND ˠ-w744 = "Y"
              AND ˤ-w745 = "Y"
              AND ᴀ-w746 = "Y"
              AND ᴥ-w747 = "Y"
              AND ᴬ-w748 = "Y"
              AND ᵜ-w749 = "Y"
              AND ᵢ-w750 = "Y"
              AND ᵥ-w751 = "Y"
              AND ᵫ-w752 = "Y"
              AND ᵷ-w753 = "Y"
              AND ᵹ-w754 = "Y"
              AND ᶾ-w755 = "Y"
              AND Ḁ-w756 = "Y"
              AND ỿ-w757 = "Y"
              AND ⁱ-w758 = "Y"
              AND ⁿ-w759 = "Y"
              AND ₐ-w760 = "Y"
              AND ₜ-w761 = "Y"
              AND K-w762 = "Y"
              AND Å-w763 = "Y"
              AND Ⅎ-w764 = "Y"
              AND ⅎ-w765 = "Y"
              AND Ⅰ-w766 = "Y"
              AND ↈ-w767 = "Y"
              AND Ⱡ-w768 = "Y"
              AND Ɀ-w769 = "Y"
              AND Ꜣ-w770 = "Y"
              AND ꞇ-w771 = "Y"
              AND Ꞌ-w772 = "Y"
              AND ꞿ-w773 = "Y"
              AND Ꟃ-w774 = "Y"
              AND ꟊ-w775 = "Y"
              AND Ꟶ-w776 = "Y"
              AND ꟿ-w777 = "Y"
              AND ꬰ-w778 = "Y"
              AND ꭚ-w779 = "Y"
              AND ꭜ-w780 = "Y"
              AND ꭤ-w781 = "Y"
              AND ꭦ-w782 = "Y"
              AND ꭩ-w783 = "Y"
              AND ﬀ-w784 = "Y"
              AND ﬆ-w785 = "Y"
              AND Ａ-w786 = "Y"
              AND Ｚ-w787 = "Y"
              AND ａ-w788 = "Y"
              AND ｚ-w789 = "Y"
              DISPLAY "Latin" END-IF.
           MOVE "Y" TO ᰀ-w790.
           MOVE "Y" TO ᰣ-w791.
           MOVE "Y" TO ᱍ-w792.
           MOVE "Y" TO ᱏ-w793.
           IF ᰀ-w790 = "Y"
              AND ᰣ-w791 = "Y"
              AND ᱍ-w792 = "Y"
              AND ᱏ-w793 = "Y"
              DISPLAY "Lepcha" END-IF.
           MOVE "Y" TO ᤀ-w794.
           MOVE "Y" TO ᤞ-w795.
           IF ᤀ-w794 = "Y"
              AND ᤞ-w795 = "Y"
              DISPLAY "Limbu" END-IF.
           MOVE "Y" TO 𐘀-w796.
           MOVE "Y" TO 𐜶-w797.
           MOVE "Y" TO 𐝀-w798.
           MOVE "Y" TO 𐝕-w799.
           MOVE "Y" TO 𐝠-w800.
           MOVE "Y" TO 𐝧-w801.
           IF 𐘀-w796 = "Y"
              AND 𐜶-w797 = "Y"
              AND 𐝀-w798 = "Y"
              AND 𐝕-w799 = "Y"
              AND 𐝠-w800 = "Y"
              AND 𐝧-w801 = "Y"
              DISPLAY "Linear_A" END-IF.
           MOVE "Y" TO 𐀀-w802.
           MOVE "Y" TO 𐀋-w803.
           MOVE "Y" TO 𐀍-w804.
           MOVE "Y" TO 𐀦-w805.
           MOVE "Y" TO 𐀨-w806.
           MOVE "Y" TO 𐀺-w807.
           MOVE "Y" TO 𐀼-w808.
           MOVE "Y" TO 𐀽-w809.
           MOVE "Y" TO 𐀿-w810.
           MOVE "Y" TO 𐁍-w811.
           MOVE "Y" TO 𐁐-w812.
           MOVE "Y" TO 𐁝-w813.
           MOVE "Y" TO 𐂀-w814.
           MOVE "Y" TO 𐃺-w815.
           IF 𐀀-w802 = "Y"
              AND 𐀋-w803 = "Y"
              AND 𐀍-w804 = "Y"
              AND 𐀦-w805 = "Y"
              AND 𐀨-w806 = "Y"
              AND 𐀺-w807 = "Y"
              AND 𐀼-w808 = "Y"
              AND 𐀽-w809 = "Y"
              AND 𐀿-w810 = "Y"
              AND 𐁍-w811 = "Y"
              AND 𐁐-w812 = "Y"
              AND 𐁝-w813 = "Y"
              AND 𐂀-w814 = "Y"
              AND 𐃺-w815 = "Y"
              DISPLAY "Linear_B" END-IF.
           MOVE "Y" TO ꓐ-w816.
           MOVE "Y" TO ꓽ-w817.
           MOVE "Y" TO 𑾰-w818.
           IF ꓐ-w816 = "Y"
              AND ꓽ-w817 = "Y"
              AND 𑾰-w818 = "Y"
              DISPLAY "Lisu" END-IF.
           MOVE "Y" TO 𐊀-w819.
           MOVE "Y" TO 𐊜-w820.
           IF 𐊀-w819 = "Y"
              AND 𐊜-w820 = "Y"
              DISPLAY "Lycian" END-IF.
           MOVE "Y" TO 𐤠-w821.
           MOVE "Y" TO 𐤹-w822.
           IF 𐤠-w821 = "Y"
              AND 𐤹-w822 = "Y"
              DISPLAY "Lydian" END-IF.
           MOVE "Y" TO 𑅐-w823.
           MOVE "Y" TO 𑅲-w824.
           MOVE "Y" TO 𑅶-w825.
           IF 𑅐-w823 = "Y"
              AND 𑅲-w824 = "Y"
              AND 𑅶-w825 = "Y"
              DISPLAY "Mahajani" END-IF.
           MOVE "Y" TO 𑻠-w826.
           MOVE "Y" TO 𑻲-w827.
           IF 𑻠-w826 = "Y"
              AND 𑻲-w827 = "Y"
              DISPLAY "Makasar" END-IF.
           MOVE "Y" TO ഄ-w828.
           MOVE "Y" TO ഌ-w829.
           MOVE "Y" TO എ-w830.
           MOVE "Y" TO ഐ-w831.
           MOVE "Y" TO ഒ-w832.
           MOVE "Y" TO ഺ-w833.
           MOVE "Y" TO ഽ-w834.
           MOVE "Y" TO ൎ-w835.
           MOVE "Y" TO ൔ-w836.
           MOVE "Y" TO ൖ-w837.
           MOVE "Y" TO ൟ-w838.
           MOVE "Y" TO ൡ-w839.
           MOVE "Y" TO ൺ-w840.
           MOVE "Y" TO ൿ-w841.
           IF ഄ-w828 = "Y"
              AND ഌ-w829 = "Y"
              AND എ-w830 = "Y"
              AND ഐ-w831 = "Y"
              AND ഒ-w832 = "Y"
              AND ഺ-w833 = "Y"
              AND ഽ-w834 = "Y"
              AND ൎ-w835 = "Y"
              AND ൔ-w836 = "Y"
              AND ൖ-w837 = "Y"
              AND ൟ-w838 = "Y"
              AND ൡ-w839 = "Y"
              AND ൺ-w840 = "Y"
              AND ൿ-w841 = "Y"
              DISPLAY "Malayalam" END-IF.
           MOVE "Y" TO ࡀ-w842.
           MOVE "Y" TO ࡘ-w843.
           IF ࡀ-w842 = "Y"
              AND ࡘ-w843 = "Y"
              DISPLAY "Mandaic" END-IF.
           MOVE "Y" TO 𐫀-w844.
           MOVE "Y" TO 𐫇-w845.
           MOVE "Y" TO 𐫉-w846.
           MOVE "Y" TO 𐫤-w847.
           IF 𐫀-w844 = "Y"
              AND 𐫇-w845 = "Y"
              AND 𐫉-w846 = "Y"
              AND 𐫤-w847 = "Y"
              DISPLAY "Manichaean" END-IF.
           MOVE "Y" TO 𑱲-w848.
           MOVE "Y" TO 𑲏-w849.
           IF 𑱲-w848 = "Y"
              AND 𑲏-w849 = "Y"
              DISPLAY "Marchen" END-IF.
           MOVE "Y" TO 𑴀-w850.
           MOVE "Y" TO 𑴆-w851.
           MOVE "Y" TO 𑴈-w852.
           MOVE "Y" TO 𑴉-w853.
           MOVE "Y" TO 𑴋-w854.
           MOVE "Y" TO 𑴰-w855.
           MOVE "Y" TO 𑵆-w856.
           IF 𑴀-w850 = "Y"
              AND 𑴆-w851 = "Y"
              AND 𑴈-w852 = "Y"
              AND 𑴉-w853 = "Y"
              AND 𑴋-w854 = "Y"
              AND 𑴰-w855 = "Y"
              AND 𑵆-w856 = "Y"
              DISPLAY "Masaram_Gondi" END-IF.
           MOVE "Y" TO 𖹀-w857.
           MOVE "Y" TO 𖹿-w858.
           IF 𖹀-w857 = "Y"
              AND 𖹿-w858 = "Y"
              DISPLAY "Medefaidrin" END-IF.
           MOVE "Y" TO ꫠ-w859.
           MOVE "Y" TO ꫪ-w860.
           MOVE "Y" TO ꫲ-w861.
           MOVE "Y" TO ꫴ-w862.
           MOVE "Y" TO ꯀ-w863.
           MOVE "Y" TO ꯢ-w864.
           IF ꫠ-w859 = "Y"
              AND ꫪ-w860 = "Y"
              AND ꫲ-w861 = "Y"
              AND ꫴ-w862 = "Y"
              AND ꯀ-w863 = "Y"
              AND ꯢ-w864 = "Y"
              DISPLAY "Meetei_Mayek" END-IF.
           MOVE "Y" TO 𞠀-w865.
           MOVE "Y" TO 𞣄-w866.
           IF 𞠀-w865 = "Y"
              AND 𞣄-w866 = "Y"
              DISPLAY "Mende_Kikakui" END-IF.
           MOVE "Y" TO 𐦠-w867.
           MOVE "Y" TO 𐦷-w868.
           MOVE "Y" TO 𐦾-w869.
           MOVE "Y" TO 𐦿-w870.
           IF 𐦠-w867 = "Y"
              AND 𐦷-w868 = "Y"
              AND 𐦾-w869 = "Y"
              AND 𐦿-w870 = "Y"
              DISPLAY "Meroitic_Cursive" END-IF.
           MOVE "Y" TO 𐦀-w871.
           MOVE "Y" TO 𐦟-w872.
           IF 𐦀-w871 = "Y"
              AND 𐦟-w872 = "Y"
              DISPLAY "Meroitic_Hieroglyphs" END-IF.
           MOVE "Y" TO 𖼀-w873.
           MOVE "Y" TO 𖽊-w874.
           MOVE "Y" TO 𖽐-w875.
           MOVE "Y" TO 𖾓-w876.
           MOVE "Y" TO 𖾟-w877.
           IF 𖼀-w873 = "Y"
              AND 𖽊-w874 = "Y"
              AND 𖽐-w875 = "Y"
              AND 𖾓-w876 = "Y"
              AND 𖾟-w877 = "Y"
              DISPLAY "Miao" END-IF.
           MOVE "Y" TO 𑘀-w878.
           MOVE "Y" TO 𑘯-w879.
           MOVE "Y" TO 𑙄-w880.
           IF 𑘀-w878 = "Y"
              AND 𑘯-w879 = "Y"
              AND 𑙄-w880 = "Y"
              DISPLAY "Modi" END-IF.
           MOVE "Y" TO ᠠ-w881.
           MOVE "Y" TO ᡸ-w882.
           MOVE "Y" TO ᢀ-w883.
           MOVE "Y" TO ᢨ-w884.
           MOVE "Y" TO ᢪ-w885.
           IF ᠠ-w881 = "Y"
              AND ᡸ-w882 = "Y"
              AND ᢀ-w883 = "Y"
              AND ᢨ-w884 = "Y"
              AND ᢪ-w885 = "Y"
              DISPLAY "Mongolian" END-IF.
           MOVE "Y" TO 𖩀-w886.
           MOVE "Y" TO 𖩞-w887.
           IF 𖩀-w886 = "Y"
              AND 𖩞-w887 = "Y"
              DISPLAY "Mro" END-IF.
           MOVE "Y" TO 𑊀-w888.
           MOVE "Y" TO 𑊆-w889.
           MOVE "Y" TO 𑊈-w890.
           MOVE "Y" TO 𑊊-w891.
           MOVE "Y" TO 𑊍-w892.
           MOVE "Y" TO 𑊏-w893.
           MOVE "Y" TO 𑊝-w894.
           MOVE "Y" TO 𑊟-w895.
           MOVE "Y" TO 𑊨-w896.
           IF 𑊀-w888 = "Y"
              AND 𑊆-w889 = "Y"
              AND 𑊈-w890 = "Y"
              AND 𑊊-w891 = "Y"
              AND 𑊍-w892 = "Y"
              AND 𑊏-w893 = "Y"
              AND 𑊝-w894 = "Y"
              AND 𑊟-w895 = "Y"
              AND 𑊨-w896 = "Y"
              DISPLAY "Multani" END-IF.
           MOVE "Y" TO က-w897.
           MOVE "Y" TO ဪ-w898.
           MOVE "Y" TO ဿ-w899.
           MOVE "Y" TO ၐ-w900.
           MOVE "Y" TO ၕ-w901.
           MOVE "Y" TO ၚ-w902.
           MOVE "Y" TO ၝ-w903.
           MOVE "Y" TO ၡ-w904.
           MOVE "Y" TO ၥ-w905.
           MOVE "Y" TO ၦ-w906.
           MOVE "Y" TO ၮ-w907.
           MOVE "Y" TO ၰ-w908.
           MOVE "Y" TO ၵ-w909.
           MOVE "Y" TO ႁ-w910.
           MOVE "Y" TO ႎ-w911.
           MOVE "Y" TO ꧠ-w912.
           MOVE "Y" TO ꧤ-w913.
           MOVE "Y" TO ꧦ-w914.
           MOVE "Y" TO ꧯ-w915.
           MOVE "Y" TO ꧺ-w916.
           MOVE "Y" TO ꧾ-w917.
           MOVE "Y" TO ꩠ-w918.
           MOVE "Y" TO ꩶ-w919.
           MOVE "Y" TO ꩺ-w920.
           MOVE "Y" TO ꩾ-w921.
           MOVE "Y" TO ꩿ-w922.
           IF က-w897 = "Y"
              AND ဪ-w898 = "Y"
              AND ဿ-w899 = "Y"
              AND ၐ-w900 = "Y"
              AND ၕ-w901 = "Y"
              AND ၚ-w902 = "Y"
              AND ၝ-w903 = "Y"
              AND ၡ-w904 = "Y"
              AND ၥ-w905 = "Y"
              AND ၦ-w906 = "Y"
              AND ၮ-w907 = "Y"
              AND ၰ-w908 = "Y"
              AND ၵ-w909 = "Y"
              AND ႁ-w910 = "Y"
              AND ႎ-w911 = "Y"
              AND ꧠ-w912 = "Y"
              AND ꧤ-w913 = "Y"
              AND ꧦ-w914 = "Y"
              AND ꧯ-w915 = "Y"
              AND ꧺ-w916 = "Y"
              AND ꧾ-w917 = "Y"
              AND ꩠ-w918 = "Y"
              AND ꩶ-w919 = "Y"
              AND ꩺ-w920 = "Y"
              AND ꩾ-w921 = "Y"
              AND ꩿ-w922 = "Y"
              DISPLAY "Myanmar" END-IF.
           MOVE "Y" TO 𐢀-w923.
           MOVE "Y" TO 𐢞-w924.
           IF 𐢀-w923 = "Y"
              AND 𐢞-w924 = "Y"
              DISPLAY "Nabataean" END-IF.
           MOVE "Y" TO 𑦠-w925.
           MOVE "Y" TO 𑦧-w926.
           MOVE "Y" TO 𑦪-w927.
           MOVE "Y" TO 𑧐-w928.
           MOVE "Y" TO 𑧡-w929.
           MOVE "Y" TO 𑧣-w930.
           IF 𑦠-w925 = "Y"
              AND 𑦧-w926 = "Y"
              AND 𑦪-w927 = "Y"
              AND 𑧐-w928 = "Y"
              AND 𑧡-w929 = "Y"
              AND 𑧣-w930 = "Y"
              DISPLAY "Nandinagari" END-IF.
           MOVE "Y" TO ᦀ-w931.
           MOVE "Y" TO ᦫ-w932.
           MOVE "Y" TO ᦰ-w933.
           MOVE "Y" TO ᧉ-w934.
           IF ᦀ-w931 = "Y"
              AND ᦫ-w932 = "Y"
              AND ᦰ-w933 = "Y"
              AND ᧉ-w934 = "Y"
              DISPLAY "New_Tai_Lue" END-IF.
           MOVE "Y" TO 𑐀-w935.
           MOVE "Y" TO 𑐴-w936.
           MOVE "Y" TO 𑑇-w937.
           MOVE "Y" TO 𑑊-w938.
           MOVE "Y" TO 𑑟-w939.
           MOVE "Y" TO 𑑡-w940.
           IF 𑐀-w935 = "Y"
              AND 𑐴-w936 = "Y"
              AND 𑑇-w937 = "Y"
              AND 𑑊-w938 = "Y"
              AND 𑑟-w939 = "Y"
              AND 𑑡-w940 = "Y"
              DISPLAY "Newa" END-IF.
           MOVE "Y" TO ߊ-w941.
           MOVE "Y" TO ߪ-w942.
           MOVE "Y" TO ߴ-w943.
           MOVE "Y" TO ߵ-w944.
           MOVE "Y" TO ߺ-w945.
           IF ߊ-w941 = "Y"
              AND ߪ-w942 = "Y"
              AND ߴ-w943 = "Y"
              AND ߵ-w944 = "Y"
              AND ߺ-w945 = "Y"
              DISPLAY "Nko" END-IF.
           MOVE "Y" TO 𖿡-w946.
           MOVE "Y" TO 𛅰-w947.
           MOVE "Y" TO 𛋻-w948.
           IF 𖿡-w946 = "Y"
              AND 𛅰-w947 = "Y"
              AND 𛋻-w948 = "Y"
              DISPLAY "Nushu" END-IF.
           MOVE "Y" TO 𞄀-w949.
           MOVE "Y" TO 𞄬-w950.
           MOVE "Y" TO 𞄷-w951.
           MOVE "Y" TO 𞄽-w952.
           MOVE "Y" TO 𞅎-w953.
           IF 𞄀-w949 = "Y"
              AND 𞄬-w950 = "Y"
              AND 𞄷-w951 = "Y"
              AND 𞄽-w952 = "Y"
              AND 𞅎-w953 = "Y"
              DISPLAY "Nyiakeng_Puachue_Hmong" END-IF.
           MOVE "Y" TO ᚁ-w954.
           MOVE "Y" TO ᚚ-w955.
           IF ᚁ-w954 = "Y"
              AND ᚚ-w955 = "Y"
              DISPLAY "Ogham" END-IF.
           MOVE "Y" TO ᱚ-w956.
           MOVE "Y" TO ᱽ-w957.
           IF ᱚ-w956 = "Y"
              AND ᱽ-w957 = "Y"
              DISPLAY "Ol_Chiki" END-IF.
           MOVE "Y" TO 𐲀-w958.
           MOVE "Y" TO 𐲲-w959.
           MOVE "Y" TO 𐳀-w960.
           MOVE "Y" TO 𐳲-w961.
           IF 𐲀-w958 = "Y"
              AND 𐲲-w959 = "Y"
              AND 𐳀-w960 = "Y"
              AND 𐳲-w961 = "Y"
              DISPLAY "Old_Hungarian" END-IF.
           MOVE "Y" TO 𐌀-w962.
           MOVE "Y" TO 𐌟-w963.
           MOVE "Y" TO 𐌭-w964.
           MOVE "Y" TO 𐌯-w965.
           IF 𐌀-w962 = "Y"
              AND 𐌟-w963 = "Y"
              AND 𐌭-w964 = "Y"
              AND 𐌯-w965 = "Y"
              DISPLAY "Old_Italic" END-IF.
           MOVE "Y" TO 𐪀-w966.
           MOVE "Y" TO 𐪜-w967.
           IF 𐪀-w966 = "Y"
              AND 𐪜-w967 = "Y"
              DISPLAY "Old_North_Arabian" END-IF.
           MOVE "Y" TO 𐍐-w968.
           MOVE "Y" TO 𐍵-w969.
           IF 𐍐-w968 = "Y"
              AND 𐍵-w969 = "Y"
              DISPLAY "Old_Permic" END-IF.
           MOVE "Y" TO 𐎠-w970.
           MOVE "Y" TO 𐏃-w971.
           MOVE "Y" TO 𐏈-w972.
           MOVE "Y" TO 𐏏-w973.
           MOVE "Y" TO 𐏑-w974.
           MOVE "Y" TO 𐏕-w975.
           IF 𐎠-w970 = "Y"
              AND 𐏃-w971 = "Y"
              AND 𐏈-w972 = "Y"
              AND 𐏏-w973 = "Y"
              AND 𐏑-w974 = "Y"
              AND 𐏕-w975 = "Y"
              DISPLAY "Old_Persian" END-IF.
           MOVE "Y" TO 𐼀-w976.
           MOVE "Y" TO 𐼜-w977.
           MOVE "Y" TO 𐼧-w978.
           IF 𐼀-w976 = "Y"
              AND 𐼜-w977 = "Y"
              AND 𐼧-w978 = "Y"
              DISPLAY "Old_Sogdian" END-IF.
           MOVE "Y" TO 𐩠-w979.
           MOVE "Y" TO 𐩼-w980.
           IF 𐩠-w979 = "Y"
              AND 𐩼-w980 = "Y"
              DISPLAY "Old_South_Arabian" END-IF.
           MOVE "Y" TO 𐰀-w981.
           MOVE "Y" TO 𐱈-w982.
           IF 𐰀-w981 = "Y"
              AND 𐱈-w982 = "Y"
              DISPLAY "Old_Turkic" END-IF.
           MOVE "Y" TO ଅ-w983.
           MOVE "Y" TO ଌ-w984.
           MOVE "Y" TO ଏ-w985.
           MOVE "Y" TO ଐ-w986.
           MOVE "Y" TO ଓ-w987.
           MOVE "Y" TO ନ-w988.
           MOVE "Y" TO ପ-w989.
           MOVE "Y" TO ର-w990.
           MOVE "Y" TO ଲ-w991.
           MOVE "Y" TO ଳ-w992.
           MOVE "Y" TO ଵ-w993.
           MOVE "Y" TO ହ-w994.
           MOVE "Y" TO ଽ-w995.
           MOVE "Y" TO ଡ଼-w996.
           MOVE "Y" TO ଢ଼-w997.
           MOVE "Y" TO ୟ-w998.
           MOVE "Y" TO ୡ-w999.
           MOVE "Y" TO ୱ-w1000.
           IF ଅ-w983 = "Y"
              AND ଌ-w984 = "Y"
              AND ଏ-w985 = "Y"
              AND ଐ-w986 = "Y"
              AND ଓ-w987 = "Y"
              AND ନ-w988 = "Y"
              AND ପ-w989 = "Y"
              AND ର-w990 = "Y"
              AND ଲ-w991 = "Y"
              AND ଳ-w992 = "Y"
              AND ଵ-w993 = "Y"
              AND ହ-w994 = "Y"
              AND ଽ-w995 = "Y"
              AND ଡ଼-w996 = "Y"
              AND ଢ଼-w997 = "Y"
              AND ୟ-w998 = "Y"
              AND ୡ-w999 = "Y"
              AND ୱ-w1000 = "Y"
              DISPLAY "Oriya" END-IF.
           MOVE "Y" TO 𐒰-w1001.
           MOVE "Y" TO 𐓓-w1002.
           MOVE "Y" TO 𐓘-w1003.
           MOVE "Y" TO 𐓻-w1004.
           IF 𐒰-w1001 = "Y"
              AND 𐓓-w1002 = "Y"
              AND 𐓘-w1003 = "Y"
              AND 𐓻-w1004 = "Y"
              DISPLAY "Osage" END-IF.
           MOVE "Y" TO 𐒀-w1005.
           MOVE "Y" TO 𐒝-w1006.
           IF 𐒀-w1005 = "Y"
              AND 𐒝-w1006 = "Y"
              DISPLAY "Osmanya" END-IF.
           MOVE "Y" TO 𖬀-w1007.
           MOVE "Y" TO 𖬯-w1008.
           MOVE "Y" TO 𖭀-w1009.
           MOVE "Y" TO 𖭃-w1010.
           MOVE "Y" TO 𖭣-w1011.
           MOVE "Y" TO 𖭷-w1012.
           MOVE "Y" TO 𖭽-w1013.
           MOVE "Y" TO 𖮏-w1014.
           IF 𖬀-w1007 = "Y"
              AND 𖬯-w1008 = "Y"
              AND 𖭀-w1009 = "Y"
              AND 𖭃-w1010 = "Y"
              AND 𖭣-w1011 = "Y"
              AND 𖭷-w1012 = "Y"
              AND 𖭽-w1013 = "Y"
              AND 𖮏-w1014 = "Y"
              DISPLAY "Pahawh_Hmong" END-IF.
           MOVE "Y" TO 𐡠-w1015.
           MOVE "Y" TO 𐡶-w1016.
           IF 𐡠-w1015 = "Y"
              AND 𐡶-w1016 = "Y"
              DISPLAY "Palmyrene" END-IF.
           MOVE "Y" TO 𑫀-w1017.
           MOVE "Y" TO 𑫸-w1018.
           IF 𑫀-w1017 = "Y"
              AND 𑫸-w1018 = "Y"
              DISPLAY "Pau_Cin_Hau" END-IF.
           MOVE "Y" TO ꡀ-w1019.
           MOVE "Y" TO ꡳ-w1020.
           IF ꡀ-w1019 = "Y"
              AND ꡳ-w1020 = "Y"
              DISPLAY "Phags_Pa" END-IF.
           MOVE "Y" TO 𐤀-w1021.
           MOVE "Y" TO 𐤕-w1022.
           IF 𐤀-w1021 = "Y"
              AND 𐤕-w1022 = "Y"
              DISPLAY "Phoenician" END-IF.
           MOVE "Y" TO 𐮀-w1023.
           MOVE "Y" TO 𐮑-w1024.
           IF 𐮀-w1023 = "Y"
              AND 𐮑-w1024 = "Y"
              DISPLAY "Psalter_Pahlavi" END-IF.
           MOVE "Y" TO ꤰ-w1025.
           MOVE "Y" TO ꥆ-w1026.
           IF ꤰ-w1025 = "Y"
              AND ꥆ-w1026 = "Y"
              DISPLAY "Rejang" END-IF.
           MOVE "Y" TO ᚠ-w1027.
           MOVE "Y" TO ᛪ-w1028.
           MOVE "Y" TO ᛮ-w1029.
           MOVE "Y" TO ᛸ-w1030.
           IF ᚠ-w1027 = "Y"
              AND ᛪ-w1028 = "Y"
              AND ᛮ-w1029 = "Y"
              AND ᛸ-w1030 = "Y"
              DISPLAY "Runic" END-IF.
           MOVE "Y" TO ࠀ-w1031.
           MOVE "Y" TO ࠕ-w1032.
           MOVE "Y" TO ࠚ-w1033.
           MOVE "Y" TO ࠤ-w1034.
           MOVE "Y" TO ࠨ-w1035.
           IF ࠀ-w1031 = "Y"
              AND ࠕ-w1032 = "Y"
              AND ࠚ-w1033 = "Y"
              AND ࠤ-w1034 = "Y"
              AND ࠨ-w1035 = "Y"
              DISPLAY "Samaritan" END-IF.
           MOVE "Y" TO ꢂ-w1036.
           MOVE "Y" TO ꢳ-w1037.
           IF ꢂ-w1036 = "Y"
              AND ꢳ-w1037 = "Y"
              DISPLAY "Saurashtra" END-IF.
           MOVE "Y" TO 𑆃-w1038.
           MOVE "Y" TO 𑆲-w1039.
           MOVE "Y" TO 𑇁-w1040.
           MOVE "Y" TO 𑇄-w1041.
           MOVE "Y" TO 𑇚-w1042.
           MOVE "Y" TO 𑇜-w1043.
           IF 𑆃-w1038 = "Y"
              AND 𑆲-w1039 = "Y"
              AND 𑇁-w1040 = "Y"
              AND 𑇄-w1041 = "Y"
              AND 𑇚-w1042 = "Y"
              AND 𑇜-w1043 = "Y"
              DISPLAY "Sharada" END-IF.
           MOVE "Y" TO 𐑐-w1044.
           MOVE "Y" TO 𐑿-w1045.
           IF 𐑐-w1044 = "Y"
              AND 𐑿-w1045 = "Y"
              DISPLAY "Shavian" END-IF.
           MOVE "Y" TO 𑖀-w1046.
           MOVE "Y" TO 𑖮-w1047.
           MOVE "Y" TO 𑗘-w1048.
           MOVE "Y" TO 𑗛-w1049.
           IF 𑖀-w1046 = "Y"
              AND 𑖮-w1047 = "Y"
              AND 𑗘-w1048 = "Y"
              AND 𑗛-w1049 = "Y"
              DISPLAY "Siddham" END-IF.
           MOVE "Y" TO අ-w1050.
           MOVE "Y" TO ඖ-w1051.
           MOVE "Y" TO ක-w1052.
           MOVE "Y" TO න-w1053.
           MOVE "Y" TO ඳ-w1054.
           MOVE "Y" TO ර-w1055.
           MOVE "Y" TO ල-w1056.
           MOVE "Y" TO ව-w1057.
           MOVE "Y" TO ෆ-w1058.
           IF අ-w1050 = "Y"
              AND ඖ-w1051 = "Y"
              AND ක-w1052 = "Y"
              AND න-w1053 = "Y"
              AND ඳ-w1054 = "Y"
              AND ර-w1055 = "Y"
              AND ල-w1056 = "Y"
              AND ව-w1057 = "Y"
              AND ෆ-w1058 = "Y"
              DISPLAY "Sinhala" END-IF.
           MOVE "Y" TO 𐼰-w1059.
           MOVE "Y" TO 𐽅-w1060.
           IF 𐼰-w1059 = "Y"
              AND 𐽅-w1060 = "Y"
              DISPLAY "Sogdian" END-IF.
           MOVE "Y" TO 𑃐-w1061.
           MOVE "Y" TO 𑃨-w1062.
           IF 𑃐-w1061 = "Y"
              AND 𑃨-w1062 = "Y"
              DISPLAY "Sora_Sompeng" END-IF.
           MOVE "Y" TO 𑩐-w1063.
           MOVE "Y" TO 𑩜-w1064.
           MOVE "Y" TO 𑪉-w1065.
           MOVE "Y" TO 𑪝-w1066.
           IF 𑩐-w1063 = "Y"
              AND 𑩜-w1064 = "Y"
              AND 𑪉-w1065 = "Y"
              AND 𑪝-w1066 = "Y"
              DISPLAY "Soyombo" END-IF.
           MOVE "Y" TO ᮃ-w1067.
           MOVE "Y" TO ᮠ-w1068.
           MOVE "Y" TO ᮮ-w1069.
           MOVE "Y" TO ᮯ-w1070.
           MOVE "Y" TO ᮺ-w1071.
           MOVE "Y" TO ᮿ-w1072.
           IF ᮃ-w1067 = "Y"
              AND ᮠ-w1068 = "Y"
              AND ᮮ-w1069 = "Y"
              AND ᮯ-w1070 = "Y"
              AND ᮺ-w1071 = "Y"
              AND ᮿ-w1072 = "Y"
              DISPLAY "Sundanese" END-IF.
           MOVE "Y" TO ꠀ-w1073.
           MOVE "Y" TO ꠁ-w1074.
           MOVE "Y" TO ꠃ-w1075.
           MOVE "Y" TO ꠅ-w1076.
           MOVE "Y" TO ꠇ-w1077.
           MOVE "Y" TO ꠊ-w1078.
           MOVE "Y" TO ꠌ-w1079.
           MOVE "Y" TO ꠢ-w1080.
           IF ꠀ-w1073 = "Y"
              AND ꠁ-w1074 = "Y"
              AND ꠃ-w1075 = "Y"
              AND ꠅ-w1076 = "Y"
              AND ꠇ-w1077 = "Y"
              AND ꠊ-w1078 = "Y"
              AND ꠌ-w1079 = "Y"
              AND ꠢ-w1080 = "Y"
              DISPLAY "Syloti_Nagri" END-IF.
           MOVE "Y" TO ܐ-w1081.
           MOVE "Y" TO ܒ-w1082.
           MOVE "Y" TO ܯ-w1083.
           MOVE "Y" TO ݍ-w1084.
           MOVE "Y" TO ݏ-w1085.
           MOVE "Y" TO ࡠ-w1086.
           MOVE "Y" TO ࡪ-w1087.
           IF ܐ-w1081 = "Y"
              AND ܒ-w1082 = "Y"
              AND ܯ-w1083 = "Y"
              AND ݍ-w1084 = "Y"
              AND ݏ-w1085 = "Y"
              AND ࡠ-w1086 = "Y"
              AND ࡪ-w1087 = "Y"
              DISPLAY "Syriac" END-IF.
           MOVE "Y" TO ᜀ-w1088.
           MOVE "Y" TO ᜌ-w1089.
           MOVE "Y" TO ᜎ-w1090.
           MOVE "Y" TO ᜑ-w1091.
           IF ᜀ-w1088 = "Y"
              AND ᜌ-w1089 = "Y"
              AND ᜎ-w1090 = "Y"
              AND ᜑ-w1091 = "Y"
              DISPLAY "Tagalog" END-IF.
           MOVE "Y" TO ᝠ-w1092.
           MOVE "Y" TO ᝬ-w1093.
           MOVE "Y" TO ᝮ-w1094.
           MOVE "Y" TO ᝰ-w1095.
           IF ᝠ-w1092 = "Y"
              AND ᝬ-w1093 = "Y"
              AND ᝮ-w1094 = "Y"
              AND ᝰ-w1095 = "Y"
              DISPLAY "Tagbanwa" END-IF.
           MOVE "Y" TO ᥐ-w1096.
           MOVE "Y" TO ᥭ-w1097.
           MOVE "Y" TO ᥰ-w1098.
           MOVE "Y" TO ᥴ-w1099.
           IF ᥐ-w1096 = "Y"
              AND ᥭ-w1097 = "Y"
              AND ᥰ-w1098 = "Y"
              AND ᥴ-w1099 = "Y"
              DISPLAY "Tai_Le" END-IF.
           MOVE "Y" TO ᨠ-w1100.
           MOVE "Y" TO ᩔ-w1101.
           MOVE "Y" TO ᪧ-w1102.
           IF ᨠ-w1100 = "Y"
              AND ᩔ-w1101 = "Y"
              AND ᪧ-w1102 = "Y"
              DISPLAY "Tai_Tham" END-IF.
           MOVE "Y" TO ꪀ-w1103.
           MOVE "Y" TO ꪯ-w1104.
           MOVE "Y" TO ꪱ-w1105.
           MOVE "Y" TO ꪵ-w1106.
           MOVE "Y" TO ꪶ-w1107.
           MOVE "Y" TO ꪹ-w1108.
           MOVE "Y" TO ꪽ-w1109.
           MOVE "Y" TO ꫀ-w1110.
           MOVE "Y" TO ꫂ-w1111.
           MOVE "Y" TO ꫛ-w1112.
           MOVE "Y" TO ꫝ-w1113.
           IF ꪀ-w1103 = "Y"
              AND ꪯ-w1104 = "Y"
              AND ꪱ-w1105 = "Y"
              AND ꪵ-w1106 = "Y"
              AND ꪶ-w1107 = "Y"
              AND ꪹ-w1108 = "Y"
              AND ꪽ-w1109 = "Y"
              AND ꫀ-w1110 = "Y"
              AND ꫂ-w1111 = "Y"
              AND ꫛ-w1112 = "Y"
              AND ꫝ-w1113 = "Y"
              DISPLAY "Tai_Viet" END-IF.
           MOVE "Y" TO 𑚀-w1114.
           MOVE "Y" TO 𑚪-w1115.
           MOVE "Y" TO 𑚸-w1116.
           IF 𑚀-w1114 = "Y"
              AND 𑚪-w1115 = "Y"
              AND 𑚸-w1116 = "Y"
              DISPLAY "Takri" END-IF.
           MOVE "Y" TO ஃ-w1117.
           MOVE "Y" TO அ-w1118.
           MOVE "Y" TO ஊ-w1119.
           MOVE "Y" TO எ-w1120.
           MOVE "Y" TO ஐ-w1121.
           MOVE "Y" TO ஒ-w1122.
           MOVE "Y" TO க-w1123.
           MOVE "Y" TO ங-w1124.
           MOVE "Y" TO ச-w1125.
           MOVE "Y" TO ஜ-w1126.
           MOVE "Y" TO ஞ-w1127.
           MOVE "Y" TO ட-w1128.
           MOVE "Y" TO ண-w1129.
           MOVE "Y" TO த-w1130.
           MOVE "Y" TO ந-w1131.
           MOVE "Y" TO ப-w1132.
           MOVE "Y" TO ம-w1133.
           MOVE "Y" TO ஹ-w1134.
           MOVE "Y" TO ௐ-w1135.
           IF ஃ-w1117 = "Y"
              AND அ-w1118 = "Y"
              AND ஊ-w1119 = "Y"
              AND எ-w1120 = "Y"
              AND ஐ-w1121 = "Y"
              AND ஒ-w1122 = "Y"
              AND க-w1123 = "Y"
              AND ங-w1124 = "Y"
              AND ச-w1125 = "Y"
              AND ஜ-w1126 = "Y"
              AND ஞ-w1127 = "Y"
              AND ட-w1128 = "Y"
              AND ண-w1129 = "Y"
              AND த-w1130 = "Y"
              AND ந-w1131 = "Y"
              AND ப-w1132 = "Y"
              AND ம-w1133 = "Y"
              AND ஹ-w1134 = "Y"
              AND ௐ-w1135 = "Y"
              DISPLAY "Tamil" END-IF.
           MOVE "Y" TO 𖿠-w1136.
           MOVE "Y" TO 𗀀-w1137.
           MOVE "Y" TO 𘟷-w1138.
           MOVE "Y" TO 𘠀-w1139.
           MOVE "Y" TO 𘫿-w1140.
           MOVE "Y" TO 𘴀-w1141.
           MOVE "Y" TO 𘴈-w1142.
           IF 𖿠-w1136 = "Y"
              AND 𗀀-w1137 = "Y"
              AND 𘟷-w1138 = "Y"
              AND 𘠀-w1139 = "Y"
              AND 𘫿-w1140 = "Y"
              AND 𘴀-w1141 = "Y"
              AND 𘴈-w1142 = "Y"
              DISPLAY "Tangut" END-IF.
           MOVE "Y" TO అ-w1143.
           MOVE "Y" TO ఌ-w1144.
           MOVE "Y" TO ఎ-w1145.
           MOVE "Y" TO ఐ-w1146.
           MOVE "Y" TO ఒ-w1147.
           MOVE "Y" TO న-w1148.
           MOVE "Y" TO ప-w1149.
           MOVE "Y" TO హ-w1150.
           MOVE "Y" TO ఽ-w1151.
           MOVE "Y" TO ౘ-w1152.
           MOVE "Y" TO ౚ-w1153.
           MOVE "Y" TO ౠ-w1154.
           MOVE "Y" TO ౡ-w1155.
           IF అ-w1143 = "Y"
              AND ఌ-w1144 = "Y"
              AND ఎ-w1145 = "Y"
              AND ఐ-w1146 = "Y"
              AND ఒ-w1147 = "Y"
              AND న-w1148 = "Y"
              AND ప-w1149 = "Y"
              AND హ-w1150 = "Y"
              AND ఽ-w1151 = "Y"
              AND ౘ-w1152 = "Y"
              AND ౚ-w1153 = "Y"
              AND ౠ-w1154 = "Y"
              AND ౡ-w1155 = "Y"
              DISPLAY "Telugu" END-IF.
           MOVE "Y" TO ހ-w1156.
           MOVE "Y" TO ޥ-w1157.
           MOVE "Y" TO ޱ-w1158.
           IF ހ-w1156 = "Y"
              AND ޥ-w1157 = "Y"
              AND ޱ-w1158 = "Y"
              DISPLAY "Thaana" END-IF.
           MOVE "Y" TO ก-w1159.
           MOVE "Y" TO ะ-w1160.
           MOVE "Y" TO า-w1161.
           MOVE "Y" TO เ-w1162.
           MOVE "Y" TO ๆ-w1163.
           IF ก-w1159 = "Y"
              AND ะ-w1160 = "Y"
              AND า-w1161 = "Y"
              AND เ-w1162 = "Y"
              AND ๆ-w1163 = "Y"
              DISPLAY "Thai" END-IF.
           MOVE "Y" TO ༀ-w1164.
           MOVE "Y" TO ཀ-w1165.
           MOVE "Y" TO ཇ-w1166.
           MOVE "Y" TO ཉ-w1167.
           MOVE "Y" TO ཬ-w1168.
           MOVE "Y" TO ྈ-w1169.
           MOVE "Y" TO ྌ-w1170.
           IF ༀ-w1164 = "Y"
              AND ཀ-w1165 = "Y"
              AND ཇ-w1166 = "Y"
              AND ཉ-w1167 = "Y"
              AND ཬ-w1168 = "Y"
              AND ྈ-w1169 = "Y"
              AND ྌ-w1170 = "Y"
              DISPLAY "Tibetan" END-IF.
           MOVE "Y" TO ⴰ-w1171.
           MOVE "Y" TO ⵧ-w1172.
           MOVE "Y" TO ⵯ-w1173.
           IF ⴰ-w1171 = "Y"
              AND ⵧ-w1172 = "Y"
              AND ⵯ-w1173 = "Y"
              DISPLAY "Tifinagh" END-IF.
           MOVE "Y" TO 𑒀-w1174.
           MOVE "Y" TO 𑒯-w1175.
           MOVE "Y" TO 𑓄-w1176.
           MOVE "Y" TO 𑓅-w1177.
           MOVE "Y" TO 𑓇-w1178.
           IF 𑒀-w1174 = "Y"
              AND 𑒯-w1175 = "Y"
              AND 𑓄-w1176 = "Y"
              AND 𑓅-w1177 = "Y"
              AND 𑓇-w1178 = "Y"
              DISPLAY "Tirhuta" END-IF.
           MOVE "Y" TO 𐎀-w1179.
           MOVE "Y" TO 𐎝-w1180.
           IF 𐎀-w1179 = "Y"
              AND 𐎝-w1180 = "Y"
              DISPLAY "Ugaritic" END-IF.
           MOVE "Y" TO ꔀ-w1181.
           MOVE "Y" TO ꘌ-w1182.
           MOVE "Y" TO ꘐ-w1183.
           MOVE "Y" TO ꘟ-w1184.
           MOVE "Y" TO ꘪ-w1185.
           MOVE "Y" TO ꘫ-w1186.
           IF ꔀ-w1181 = "Y"
              AND ꘌ-w1182 = "Y"
              AND ꘐ-w1183 = "Y"
              AND ꘟ-w1184 = "Y"
              AND ꘪ-w1185 = "Y"
              AND ꘫ-w1186 = "Y"
              DISPLAY "Vai" END-IF.
           MOVE "Y" TO 𞋀-w1187.
           MOVE "Y" TO 𞋫-w1188.
           IF 𞋀-w1187 = "Y"
              AND 𞋫-w1188 = "Y"
              DISPLAY "Wancho" END-IF.
           MOVE "Y" TO 𑢠-w1189.
           MOVE "Y" TO 𑣟-w1190.
           MOVE "Y" TO 𑣿-w1191.
           IF 𑢠-w1189 = "Y"
              AND 𑣟-w1190 = "Y"
              AND 𑣿-w1191 = "Y"
              DISPLAY "Warang_Citi" END-IF.
           MOVE "Y" TO 𐺀-w1192.
           MOVE "Y" TO 𐺩-w1193.
           MOVE "Y" TO 𐺰-w1194.
           MOVE "Y" TO 𐺱-w1195.
           IF 𐺀-w1192 = "Y"
              AND 𐺩-w1193 = "Y"
              AND 𐺰-w1194 = "Y"
              AND 𐺱-w1195 = "Y"
              DISPLAY "Yezidi" END-IF.
           MOVE "Y" TO ꀀ-w1196.
           MOVE "Y" TO ꒌ-w1197.
           IF ꀀ-w1196 = "Y"
              AND ꒌ-w1197 = "Y"
              DISPLAY "Yi" END-IF.
           MOVE "Y" TO 𑨀-w1198.
           MOVE "Y" TO 𑨋-w1199.
           MOVE "Y" TO 𑨲-w1200.
           MOVE "Y" TO 𑨺-w1201.
           IF 𑨀-w1198 = "Y"
              AND 𑨋-w1199 = "Y"
              AND 𑨲-w1200 = "Y"
              AND 𑨺-w1201 = "Y"
              DISPLAY "Zanabazar_Square" END-IF.
           STOP RUN.
