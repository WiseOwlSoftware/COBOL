      *>--- conformance-case
      *> id: GR-14_6_6-1
      *> rules: [GR-14.6.6-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.6 GR1 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-START     PIC X(80).
       01  D-AFTER     PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE("20240115") TO D-START
           SET LOCALE LC-ALL TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20240115") TO D-AFTER
           IF D-START = D-AFTER
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
