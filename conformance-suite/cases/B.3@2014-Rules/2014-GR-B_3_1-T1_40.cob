      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_40
      *> rules: [2014-GR-B.3.1-T1.40]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 40 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R40A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0Xာိီုူေဲံ့း္ၖၗၘၙZ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0Xာိီုူေဲံ့း္ၖၗၘၙZ
           IF A0Xာိီုူေဲံ့း္ၖၗၘၙZ = "N" AND A0Xာိီုူေဲံ့း္ၖၗၘၙZ = "N"
               DISPLAY "ROW 40 OK"
           END-IF.
           STOP RUN.
