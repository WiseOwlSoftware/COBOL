      *>--- conformance-case
      *> id: GR-14_8_3_3-L3_3
      *> rules: [GR-14.8.3.3-L3.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 GRL3.3 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NG-A PIC N(3).
          05 NG-B PIC N(2).
       PROCEDURE DIVISION.
           MOVE ALL N"X" TO NG
           CALL "SUBP" RETURNING NG
           IF NG-A = N"HEL"
              DISPLAY "A OK"
           ELSE
              DISPLAY "A BAD"
           END-IF
           IF NG-B = N"LO"
              DISPLAY "B OK"
           ELSE
              DISPLAY "B BAD"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"HELLO" TO R
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
