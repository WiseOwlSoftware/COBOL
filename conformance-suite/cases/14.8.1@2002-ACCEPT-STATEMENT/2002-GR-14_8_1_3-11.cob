      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-11
      *> rules: [2002-GR-14.8.1.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR11 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TIMETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T8              PIC 9(8).
       01  T8R REDEFINES T8.
           05  HH          PIC 99.
           05  MM          PIC 99.
           05  SS          PIC 99.
           05  CC          PIC 99.
       01  TX              PIC X(10).
       01  TN              PIC 9(10).
       01  TNR REDEFINES TN.
           05  TN-HI       PIC 99.
           05  FILLER      PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT T8 FROM TIME
           IF T8 IS NUMERIC AND HH <= 23 AND MM <= 59
              AND SS IS NUMERIC AND CC <= 99
               DISPLAY "FORMAT OK"
           ELSE
               DISPLAY "FORMAT BAD"
           END-IF
           ACCEPT TX FROM TIME
           IF TX(9:2) = SPACES AND TX(1:8) IS NUMERIC
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           ACCEPT TN FROM TIME
           IF TN IS NUMERIC AND TN-HI = 0
               DISPLAY "NUMERIC OK"
           ELSE
               DISPLAY "NUMERIC BAD"
           END-IF
           STOP RUN.
