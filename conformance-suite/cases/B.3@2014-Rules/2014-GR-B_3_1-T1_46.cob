      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_46
      *> rules: [2014-GR-B.3.1-T1.46]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 46 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R46A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XᚠᚡᚢᚣᚤᚥᚦᚧᚨᚩᚪᚫᚬᚭᚮᚯᚰᚱᚲᚳZ PIC X VALUE "Y".
       01 A1XᚴᚵᚶᚷᚸᚹᚺᚻᚼᚽᚾᚿᛀᛁᛂᛃᛄᛅᛆᛇZ PIC X VALUE "Y".
       01 A2XᛈᛉᛊᛋᛌᛍᛎᛏᛐᛑᛒᛓᛔᛕᛖᛗᛘᛙᛚᛛZ PIC X VALUE "Y".
       01 A3XᛜᛝᛞᛟᛠᛡᛢᛣᛤᛥᛦᛧᛨᛩᛪᛮᛯᛰZ PIC X VALUE "Y".
       01 ᚠF0 PIC X VALUE "Y".
       01 L0ᛪ PIC X VALUE "Y".
       01 ᛮF1 PIC X VALUE "Y".
       01 L1ᛰ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XᚠᚡᚢᚣᚤᚥᚦᚧᚨᚩᚪᚫᚬᚭᚮᚯᚰᚱᚲᚳZ
           IF A0XᚠᚡᚢᚣᚤᚥᚦᚧᚨᚩᚪᚫᚬᚭᚮᚯᚰᚱᚲᚳZ = "N" AND L1ᛰ = "Y"
               DISPLAY "ROW 46 OK"
           END-IF.
           STOP RUN.
