      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_51
      *> rules: [2014-GR-B.3.1-T1.51]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 51 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R51A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XぁあぃいぅうぇえぉおかがきぎくぐけげこごZ PIC X VALUE "Y".
       01 A1XさざしじすずせぜそぞただちぢっつづてでとZ PIC X VALUE "Y".
       01 A2XどなにぬねのはばぱひびぴふぶぷへべぺほぼZ PIC X VALUE "Y".
       01 A3XぽまみむめもゃやゅゆょよらりるれろゎわゐZ PIC X VALUE "Y".
       01 A4XゑをんゔZ PIC X VALUE "Y".
       01 ぁF0 PIC X VALUE "Y".
       01 L0ゔ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XぁあぃいぅうぇえぉおかがきぎくぐけげこごZ
           IF A0XぁあぃいぅうぇえぉおかがきぎくぐけげこごZ = "N" AND L0ゔ = "Y"
               DISPLAY "ROW 51 OK"
           END-IF.
           STOP RUN.
