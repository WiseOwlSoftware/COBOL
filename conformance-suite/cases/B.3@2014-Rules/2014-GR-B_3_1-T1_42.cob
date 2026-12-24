      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_42
      *> rules: [2014-GR-B.3.1-T1.42]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 42 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R42A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XሀሃሆለሧቆቈቊቋቍቐቓቖቘቚቛቝበታኆZ PIC X VALUE "Y".
       01 A1XኈኊኋኍነኟኮኰኲኳኵኸኻኾዀዂዃዅወዋZ PIC X VALUE "Y".
       01 A2XዎዐዓዖዘዣዮደዿጎጐጒጓጕጘጛጞጠጳፆZ PIC X VALUE "Y".
       01 A3XፈፑፚZ PIC X VALUE "Y".
       01 ሀF0 PIC X VALUE "Y".
       01 L0ሆ PIC X VALUE "Y".
       01 ለF1 PIC X VALUE "Y".
       01 L1ቆ PIC X VALUE "Y".
       01 ቈF2 PIC X VALUE "Y".
       01 L2ቈ PIC X VALUE "Y".
       01 ቊF3 PIC X VALUE "Y".
       01 L3ቍ PIC X VALUE "Y".
       01 ቐF4 PIC X VALUE "Y".
       01 L4ቖ PIC X VALUE "Y".
       01 ቘF5 PIC X VALUE "Y".
       01 L5ቘ PIC X VALUE "Y".
       01 ቚF6 PIC X VALUE "Y".
       01 L6ቝ PIC X VALUE "Y".
       01 በF7 PIC X VALUE "Y".
       01 L7ኆ PIC X VALUE "Y".
       01 ኈF8 PIC X VALUE "Y".
       01 L8ኈ PIC X VALUE "Y".
       01 ኊF9 PIC X VALUE "Y".
       01 L9ኍ PIC X VALUE "Y".
       01 ነF10 PIC X VALUE "Y".
       01 L10ኮ PIC X VALUE "Y".
       01 ኰF11 PIC X VALUE "Y".
       01 L11ኰ PIC X VALUE "Y".
       01 ኲF12 PIC X VALUE "Y".
       01 L12ኵ PIC X VALUE "Y".
       01 ኸF13 PIC X VALUE "Y".
       01 L13ኾ PIC X VALUE "Y".
       01 ዀF14 PIC X VALUE "Y".
       01 L14ዀ PIC X VALUE "Y".
       01 ዂF15 PIC X VALUE "Y".
       01 L15ዅ PIC X VALUE "Y".
       01 ወF16 PIC X VALUE "Y".
       01 L16ዎ PIC X VALUE "Y".
       01 ዐF17 PIC X VALUE "Y".
       01 L17ዖ PIC X VALUE "Y".
       01 ዘF18 PIC X VALUE "Y".
       01 L18ዮ PIC X VALUE "Y".
       01 ደF19 PIC X VALUE "Y".
       01 L19ጎ PIC X VALUE "Y".
       01 ጐF20 PIC X VALUE "Y".
       01 L20ጐ PIC X VALUE "Y".
       01 ጒF21 PIC X VALUE "Y".
       01 L21ጕ PIC X VALUE "Y".
       01 ጘF22 PIC X VALUE "Y".
       01 L22ጞ PIC X VALUE "Y".
       01 ጠF23 PIC X VALUE "Y".
       01 L23ፆ PIC X VALUE "Y".
       01 ፈF24 PIC X VALUE "Y".
       01 L24ፚ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XሀሃሆለሧቆቈቊቋቍቐቓቖቘቚቛቝበታኆZ
           IF A0XሀሃሆለሧቆቈቊቋቍቐቓቖቘቚቛቝበታኆZ = "N" AND L24ፚ = "Y"
               DISPLAY "ROW 42 OK"
           END-IF.
           STOP RUN.
