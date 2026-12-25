      *>--- conformance-case
      *> id: 2014-GR-14_9_1_3-11
      *> rules: [2014-GR-14.9.1.3-11, 2002-GR-14.8.1.3-11,
      *>    GR-14.9.1.4-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.1.3 GR11 (ACCEPT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCGR11.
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
       01 T1.
          05 HH PIC 99.
          05 MI PIC 99.
          05 SS PIC 99.
          05 CS PIC 99.
       01 X             PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM CAPTURE WITH TEST AFTER
               UNTIL C1 (1:8) = C2 (1:8).
           IF T1 IS NUMERIC AND HH <= 23 AND MI <= 59
              AND SS <= 59 AND CS <= 99
               DISPLAY "RANGES"
           ELSE
               DISPLAY "RANGES WRONG " T1.
           IF T1 NOT < C1 (9:8) AND T1 NOT > C2 (9:8)
               DISPLAY "HHMMSSCC OF NOW"
           ELSE
               DISPLAY "LAYOUT WRONG " T1 " " C1 (9:8).
           IF X (1:8) IS NUMERIC AND X (9:2) = SPACES
               DISPLAY "EIGHT"
           ELSE
               DISPLAY "EIGHT WRONG [" X "]".
           STOP RUN.
       CAPTURE.
           MOVE FUNCTION CURRENT-DATE TO C1.
           ACCEPT T1 FROM TIME.
           ACCEPT X FROM TIME.
           MOVE FUNCTION CURRENT-DATE TO C2.
