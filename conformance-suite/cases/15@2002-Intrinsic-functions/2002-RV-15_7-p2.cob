      *>--- conformance-case
      *> id: 2002-RV-15_7-p2
      *> rules: [2002-RV-15.7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.7 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9V9 VALUE 0.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE E = FUNCTION ABS(-2.5)
           DISPLAY E
           COMPUTE R = FUNCTION ABS(-2.5) * 2
           MOVE R TO E
           DISPLAY E
           IF FUNCTION ABS(-2.5) > 2
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           STOP RUN.
