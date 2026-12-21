      *>--- conformance-case
      *> id: 2002-RV-15_18-p2-2
      *> rules: [2002-RV-15.18-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2YINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M-E PIC ZZZ9.
       01 I-E PIC Z(7)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MOD(
               FUNCTION DATE-TO-YYYYMMDD(850315 50 2000) 10000)
               TO M-E
           DISPLAY M-E
           MOVE FUNCTION INTEGER-OF-DATE(
               FUNCTION DATE-TO-YYYYMMDD(850315 50 2000))
               TO I-E
           DISPLAY I-E
           STOP RUN.
