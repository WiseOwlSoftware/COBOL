      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_49
      *> rules: [2014-GR-B.3.1-T1.49]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 49 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R49A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XᠠᠡᠢᠣᠤᠥᠦᠧᠨᠩᠪᠫᠬᠭᠮᠯᠰᠱᠲᠳZ PIC X VALUE "Y".
       01 A1XᠴᠵᠶᠷᠸᠹᠺᠻᠼᠽᠾᠿᡀᡁᡂᡃᡄᡅᡆᡇZ PIC X VALUE "Y".
       01 A2XᡈᡉᡊᡋᡌᡍᡎᡏᡐᡑᡒᡓᡔᡕᡖᡗᡘᡙᡚᡛZ PIC X VALUE "Y".
       01 A3XᡜᡝᡞᡟᡠᡡᡢᡣᡤᡥᡦᡧᡨᡩᡪᡫᡬᡭᡮᡯZ PIC X VALUE "Y".
       01 A4XᡰᡱᡲᡳᡴᡵᡶᡷᢀᢁᢂᢃᢄᢅᢆᢇᢈᢉᢊᢋZ PIC X VALUE "Y".
       01 A5XᢌᢍᢎᢏᢐᢑᢒᢓᢔᢕᢖᢗᢘᢙᢚᢛᢜᢝᢞᢟZ PIC X VALUE "Y".
       01 A6XᢠᢡᢢᢣᢤᢥᢦᢧᢨZ PIC X VALUE "Y".
       01 ᠠF0 PIC X VALUE "Y".
       01 L0ᡂ PIC X VALUE "Y".
       01 ᡃF1 PIC X VALUE "Y".
       01 L1ᡃ PIC X VALUE "Y".
       01 ᡄF2 PIC X VALUE "Y".
       01 L2ᡷ PIC X VALUE "Y".
       01 ᢀF3 PIC X VALUE "Y".
       01 L3ᢨ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XᠠᠡᠢᠣᠤᠥᠦᠧᠨᠩᠪᠫᠬᠭᠮᠯᠰᠱᠲᠳZ
           IF A0XᠠᠡᠢᠣᠤᠥᠦᠧᠨᠩᠪᠫᠬᠭᠮᠯᠰᠱᠲᠳZ = "N" AND L3ᢨ = "Y"
               DISPLAY "ROW 49 OK"
           END-IF.
           STOP RUN.
