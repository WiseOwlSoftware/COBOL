      *>--- conformance-case
      *> id: 2014-GR-14_9_1_3-6
      *> rules: [2014-GR-14.9.1.3-6, 2014-RV-15.18-p1,
      *>    2002-GR-14.8.1.3-6, GR-14.9.1.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.1.3 GR6 (ACCEPT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCGR6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1            PIC X(21).
       01 C2            PIC X(21).
       01 T1            PIC X(8).
       01 T2            PIC X(8).
       01 D8            PIC 9(8).
       01 DED           PIC 9999/99/99.
       01 DNAT          PIC N(8) USAGE NATIONAL.
       01 DSGN          PIC S9(8) SIGN LEADING SEPARATE.
       01 DDEC          PIC 9(8)V99.
       01 DED-X         PIC X(10).
       01 DSGN-X        PIC +9(8).
       01 DDEC-X        PIC 9(8).99.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM CAPTURE WITH TEST AFTER
               UNTIL C1 (1:8) = C2 (1:8).
           IF T1 NOT < C1 (9:8) AND T1 NOT > C2 (9:8)
               DISPLAY "TIME IS NOW"
           ELSE
               DISPLAY "TIME WRONG " T1 " " C1 (9:8).
           IF D8 = FUNCTION NUMVAL (C1 (1:8))
               DISPLAY "DATE IS TODAY"
           ELSE
               DISPLAY "DATE WRONG".
           MOVE DED TO DED-X.
           IF DED-X (1:4) = C1 (1:4) AND DED-X (5:1) = "/"
              AND DED-X (6:2) = C1 (5:2) AND DED-X (8:1) = "/"
              AND DED-X (9:2) = C1 (7:2)
               DISPLAY "EDITED"
           ELSE
               DISPLAY "EDITED WRONG " DED-X.
           IF DNAT = FUNCTION NATIONAL-OF (C1 (1:8))
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "NATIONAL WRONG".
           MOVE DSGN TO DSGN-X.
           IF DSGN-X (1:1) = "+" AND DSGN-X (2:8) = C1 (1:8)
               DISPLAY "SIGNED"
           ELSE
               DISPLAY "SIGNED WRONG " DSGN-X.
           MOVE DDEC TO DDEC-X.
           IF DDEC-X (1:8) = C1 (1:8) AND DDEC-X (10:2) = "00"
               DISPLAY "DECIMAL"
           ELSE
               DISPLAY "DECIMAL WRONG " DDEC-X.
           STOP RUN.
       CAPTURE.
           MOVE FUNCTION CURRENT-DATE TO C1.
           ACCEPT T1 FROM TIME.
           ACCEPT D8 FROM DATE YYYYMMDD.
           ACCEPT DED FROM DATE YYYYMMDD.
           ACCEPT DNAT FROM DATE YYYYMMDD.
           ACCEPT DSGN FROM DATE YYYYMMDD.
           ACCEPT DDEC FROM DATE YYYYMMDD.
           MOVE FUNCTION CURRENT-DATE TO C2.
