      *>--- conformance-case
      *> id: 2014-FMT-14_9_4_1-legal
      *> rules: [2014-FMT-14.9.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.1 (CALL statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.4.1 - Format 3 (program-prototype) prints only
      *> ON EXCEPTION and NOT ON EXCEPTION; ON OVERFLOW is Format 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1SUC IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(3).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM N1SUC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1CTL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM N1SUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL N1SUC USING X
               ON EXCEPTION DISPLAY "NOT FOUND"
           END-CALL
           DISPLAY "END"
           STOP RUN.
       END PROGRAM N1CTL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1SUC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(3).
       PROCEDURE DIVISION USING L-X.
       P1.
           DISPLAY "SUB " L-X.
       END PROGRAM N1SUC.
