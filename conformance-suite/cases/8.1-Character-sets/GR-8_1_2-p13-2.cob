      *>--- conformance-case
      *> id: GR-8_1_2-p13-2
      *> rules: [GR-8.1.2-p13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2 (Character sets). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-01 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATECUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS N"$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC PIC N.
       01 W  PIC 9(3).
       01 EE PIC +9.9E+99 USAGE NATIONAL.
       01 NM PIC $99 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 15 TO EE.
           MOVE EE(5:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "E=" W.
           MOVE 5 TO NM.
           MOVE NM(1:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "CUR=" W.
           STOP RUN.
