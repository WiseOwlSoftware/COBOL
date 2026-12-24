      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_53
      *> rules: [2014-GR-B.3.1-T1.53]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 53 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R53A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘZ PIC X VALUE "Y".
       01 A1XㄙㄚㄛㄜㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦㄧㄨㄩㄪㄫㄬZ PIC X VALUE "Y".
       01 A2XㆠㆡㆢㆣㆤㆥㆦㆧㆨㆩㆪㆫㆬㆭㆮㆯㆰㆱㆲㆳZ PIC X VALUE "Y".
       01 A3XㆴㆵㆶㆷZ PIC X VALUE "Y".
       01 ㄅF0 PIC X VALUE "Y".
       01 L0ㄬ PIC X VALUE "Y".
       01 ㆠF1 PIC X VALUE "Y".
       01 L1ㆷ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘZ
           IF A0XㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘZ = "N" AND L1ㆷ = "Y"
               DISPLAY "ROW 53 OK"
           END-IF.
           STOP RUN.
