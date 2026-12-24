      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_55
      *> rules: [2014-GR-B.3.1-T1.55]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 55 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R55A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XꀀꉆꒌZ PIC X VALUE "Y".
       01 ꀀF0 PIC X VALUE "Y".
       01 L0ꒌ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XꀀꉆꒌZ
           IF A0XꀀꉆꒌZ = "N" AND L0ꒌ = "Y"
               DISPLAY "ROW 55 OK"
           END-IF.
           STOP RUN.
