      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_54
      *> rules: [2014-GR-B.3.1-T1.54]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 54 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R54A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0X㐀䃚䶵一盒龥﨎﨏﨑﨓﨔﨟﨡﨣﨤﨧﨨﨩Z PIC X VALUE "Y".
       01 㐀F0 PIC X VALUE "Y".
       01 L0䶵 PIC X VALUE "Y".
       01 一F1 PIC X VALUE "Y".
       01 L1龥 PIC X VALUE "Y".
       01 﨎F2 PIC X VALUE "Y".
       01 L2﨏 PIC X VALUE "Y".
       01 﨑F3 PIC X VALUE "Y".
       01 L3﨑 PIC X VALUE "Y".
       01 﨓F4 PIC X VALUE "Y".
       01 L4﨔 PIC X VALUE "Y".
       01 﨟F5 PIC X VALUE "Y".
       01 L5﨟 PIC X VALUE "Y".
       01 﨡F6 PIC X VALUE "Y".
       01 L6﨡 PIC X VALUE "Y".
       01 﨣F7 PIC X VALUE "Y".
       01 L7﨤 PIC X VALUE "Y".
       01 﨧F8 PIC X VALUE "Y".
       01 L8﨩 PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0X㐀䃚䶵一盒龥﨎﨏﨑﨓﨔﨟﨡﨣﨤﨧﨨﨩Z
           IF A0X㐀䃚䶵一盒龥﨎﨏﨑﨓﨔﨟﨡﨣﨤﨧﨨﨩Z = "N" AND L8﨩 = "Y"
               DISPLAY "ROW 54 OK"
           END-IF.
           STOP RUN.
