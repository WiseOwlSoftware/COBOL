      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf05_03
      *> rules: [1989-FMT-A.2.11.2]
      *> accept: [85]
      *>---
      * §1989:A.2.11.2 - the format FUNCTION CURRENT-DATE (no argument
      *    list), accepted at 85 as a MOVE sender and a reference-
      *    modified operand. The value is the clock, so only its SHAPE
      *    is pinned, from
      * §1989:A.2.11.1 "returns a 21-character alphanumeric value" and
      *    the table of §1989:A.2.11.3 RV1 ("Four numeric digits of the
      *    year ..."):
      * L21 a 30-character receiver holds 21 characters then spaces;
      * DIG positions 1-16 and 18-21 are digits; S17 position 17 is -, +
      *    or 0;
      * MON 01-12, DAY 01-31, HMS hours 00-23, minutes and seconds
      *    00-59;
      * RM4 FUNCTION CURRENT-DATE (1:4) is the 4-digit year alone.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0503.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W30             PIC X(30).
       01  CDT             PIC X(21).
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION CURRENT-DATE TO W30.
           IF W30 (22:9) = SPACES AND W30 (21:1) NOT = SPACE
               DISPLAY "L21=Y"
           ELSE
               DISPLAY "L21=N [" W30 "]".
           MOVE FUNCTION CURRENT-DATE TO CDT.
           IF CDT (1:16) IS NUMERIC AND CDT (18:4) IS NUMERIC
               DISPLAY "DIG=Y"
           ELSE
               DISPLAY "DIG=N [" CDT "]".
           IF CDT (17:1) = "-" OR "+" OR "0"
               DISPLAY "S17=Y"
           ELSE
               DISPLAY "S17=N [" CDT "]".
           IF CDT (5:2) NOT < "01" AND CDT (5:2) NOT > "12"
               DISPLAY "MON=Y"
           ELSE
               DISPLAY "MON=N [" CDT "]".
           IF CDT (7:2) NOT < "01" AND CDT (7:2) NOT > "31"
               DISPLAY "DAY=Y"
           ELSE
               DISPLAY "DAY=N [" CDT "]".
           IF CDT (9:2) NOT > "23" AND CDT (11:2) NOT > "59"
                   AND CDT (13:2) NOT > "59"
               DISPLAY "HMS=Y"
           ELSE
               DISPLAY "HMS=N [" CDT "]".
           MOVE FUNCTION CURRENT-DATE (1:4) TO W30.
           IF W30 (1:4) IS NUMERIC AND W30 (5:26) = SPACES
               DISPLAY "RM4=Y"
           ELSE
               DISPLAY "RM4=N [" W30 "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0503.
      *>--- test
      *> id: 1989-GR-A_2_11_1-p1
      *> rules: [1989-GR-A.2.11.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.11.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1981).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe current-date-85: CURRENT-DATE: value and type (the control of current-date-type-refused-85)
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCURRENT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION CURRENT-DATE TO X.
           IF X(1:16) IS NUMERIC
               DISPLAY "OK   positions 1-16 are digits"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL positions 1-16 are digits"
           END-IF.
           IF X(17:1) = "-" OR X(17:1) = "+" OR X(17:1) = "0"
               DISPLAY "OK   position 17 is - + or 0"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL position 17 is - + or 0"
           END-IF.
           IF X(18:4) IS NUMERIC
               DISPLAY "OK   positions 18-21 are digits"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL positions 18-21 are digits"
           END-IF.
           IF X(5:2) >= "01" AND X(5:2) <= "12"
               DISPLAY "OK   month 01-12"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL month 01-12"
           END-IF.
           IF X(22:9) = SPACES
               DISPLAY "OK   nothing past position 21"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL nothing past position 21"
           END-IF.
           COMPUTE N = FUNCTION LENGTH(FUNCTION CURRENT-DATE).
           IF N = 21
               DISPLAY "OK   21 characters"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL 21 characters"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PCURRENT.
      *>--- test
      *> id: 1989-RV-A_2_11_3-1
      *> rules: [1989-RV-A.2.11.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.11.3 RV1 (THE CURRENT-DATE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CD.
           05  WS-YEAR   PIC 9(4).
           05  WS-MONTH  PIC 9(2).
           05  WS-DAY    PIC 9(2).
           05  WS-HOUR   PIC 9(2).
           05  WS-MIN    PIC 9(2).
           05  WS-SEC    PIC 9(2).
           05  WS-HUND   PIC 9(2).
           05  WS-SIGN   PIC X.
           05  WS-OFFH   PIC 9(2).
           05  WS-OFFM   PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE TO WS-CD.
           IF WS-YEAR NUMERIC AND WS-MONTH NUMERIC AND
              WS-DAY NUMERIC AND WS-HOUR NUMERIC AND
              WS-MIN NUMERIC AND WS-SEC NUMERIC AND
              WS-HUND NUMERIC AND WS-OFFH NUMERIC AND
              WS-OFFM NUMERIC
               DISPLAY "DIGITS OK"
           ELSE
               DISPLAY "DIGITS BAD".
           IF WS-MONTH >= 1 AND WS-MONTH <= 12 AND
              WS-DAY >= 1 AND WS-DAY <= 31 AND
              WS-HOUR <= 23 AND WS-MIN <= 59 AND
              WS-SEC <= 59
               DISPLAY "RANGES OK"
           ELSE
               DISPLAY "RANGES BAD".
           IF (WS-SIGN = "0" AND WS-OFFH = 0 AND WS-OFFM = 0) OR
              (WS-SIGN = "+" AND WS-OFFH <= 13 AND WS-OFFM <= 59)
              OR
              (WS-SIGN = "-" AND WS-OFFH <= 12 AND WS-OFFM <= 59)
               DISPLAY "OFFSET OK"
           ELSE
               DISPLAY "OFFSET BAD".
           EXIT PROGRAM.
       END PROGRAM CDTEST.
