      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f39_06
      *> rules: [1989-FMT-A.2.46.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.46.2 - the general format FUNCTION WHEN-COMPILED,
      *> with no argument list, written as a MOVE source and as the
      *> argument of FUNCTION LENGTH. The value is the compilation
      *> time, so no digit of it is printed: the program prints the
      *> length, 21 by the positions 1 through 21 of §1989:A.2.46.3
      *> RV1, and whether positions 1 through 16 are all digits, as
      *> RV1 states they are. A leg fails on a refused format or on a
      *> value not of that shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3906.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WC.
           02  WC-STAMP    PIC X(16).
           02  WC-REST     PIC X(5).
       01  LEN             PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED TO WC.
           COMPUTE LEN = FUNCTION LENGTH (FUNCTION WHEN-COMPILED).
           MOVE LEN TO LEN-E
           DISPLAY "LEN=" LEN-E.
           IF WC-STAMP IS NUMERIC
               DISPLAY "DIGITS=YES"
           ELSE
               DISPLAY "DIGITS=NO"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F3906.
      *>--- test
      *> id: 1989-RV-A_2_46_1-p1
      *> rules: [1989-RV-A.2.46.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.46.1 p1 (THE WHEN-COMPILED FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 rows pass (w20262131i) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * PB5453 rows pass: the s-21 WHEN-COMPILED probe made deterministic
      * (its WC= line and its compile-day = run-day check dropped).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21WC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           MOVE FUNCTION WHEN-COMPILED TO X.
           IF NOT (X(1:16) IS NUMERIC)
               DISPLAY "BAD WC1" MOVE 1 TO E.
           IF NOT (X(22:9) = SPACES)
               DISPLAY "BAD WC2" MOVE 1 TO E.
           IF NOT (X(17:1) = "+" OR X(17:1) = "-" OR X(17:1) = "0")
               DISPLAY "BAD WC3" MOVE 1 TO E.
           IF NOT (X(5:2) >= "01" AND X(5:2) <= "12")
               DISPLAY "BAD WC5" MOVE 1 TO E.
           MOVE FUNCTION WHEN-COMPILED(1:4) TO X.
           IF E = 0 DISPLAY "S21WC OK" ELSE DISPLAY "S21WC FAIL".
           EXIT PROGRAM.
       END PROGRAM S21WC.
      *>--- test
      *> id: 1989-RV-A_2_46_3-1
      *> rules: [1989-RV-A.2.46.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.46.3 RV1 (THE WHEN-COMPILED FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WC.
           02  WC-YEAR  PIC 9(4).
           02  WC-MON   PIC 99.
           02  WC-DAY   PIC 99.
           02  WC-HOUR  PIC 99.
           02  WC-MIN   PIC 99.
           02  WC-SEC   PIC 99.
           02  WC-HUN   PIC 99.
           02  WC-SIGN  PIC X.
           02  WC-OFFH  PIC 99.
           02  WC-OFFM  PIC 99.
       01  OK-FLAG      PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED TO WC.
           IF FUNCTION LENGTH (FUNCTION WHEN-COMPILED) NOT = 21
               MOVE "N" TO OK-FLAG
           END-IF.
           IF WC-YEAR NOT NUMERIC OR WC-MON NOT NUMERIC
              OR WC-DAY NOT NUMERIC OR WC-HOUR NOT NUMERIC
              OR WC-MIN NOT NUMERIC OR WC-SEC NOT NUMERIC
              OR WC-HUN NOT NUMERIC OR WC-OFFH NOT NUMERIC
              OR WC-OFFM NOT NUMERIC
               MOVE "N" TO OK-FLAG
           ELSE
               IF WC-MON < 1 OR WC-MON > 12
                  OR WC-DAY < 1 OR WC-DAY > 31
                  OR WC-HOUR > 23 OR WC-MIN > 59
                  OR WC-SEC > 59 OR WC-OFFM > 59
                   MOVE "N" TO OK-FLAG
               END-IF
               IF WC-SIGN = "-"
                   IF WC-OFFH > 12
                       MOVE "N" TO OK-FLAG
                   END-IF
               ELSE
                   IF WC-SIGN = "+"
                       IF WC-OFFH > 13
                           MOVE "N" TO OK-FLAG
                       END-IF
                   ELSE
                       IF WC-SIGN = "0"
                           IF WC-OFFH NOT = 0 OR WC-OFFM NOT = 0
                               MOVE "N" TO OK-FLAG
                           END-IF
                       ELSE
                           MOVE "N" TO OK-FLAG
                       END-IF
                   END-IF
               END-IF
           END-IF.
           IF OK-FLAG = "Y"
               DISPLAY "WHEN-COMPILED OK"
           ELSE
               DISPLAY "WHEN-COMPILED BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM WCTEST.
      *>--- test
      *> id: g85_f40_01
      *> rules: [1989-RV-A.2.46.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.46.3 RV1 - the 21 character positions of
      *> WHEN-COMPILED: lines 1-3 pin the length, the digit fields
      *> and their ranges, and the sign/offset positions 17-21 (a
      *> '0' sign carries 0000; '-' at most 12 hours; '+' at most
      *> 13); line 6 pins that 1-16 are the LOCAL time and 17-21 its
      *> difference from Greenwich Mean Time, by converting the stamp
      *> and the run's CURRENT-DATE to one Greenwich instant.
      *> §1989:A.2.46.3 RV2 - the value is the date and time of
      *> compilation of the source program: line 5 pins that a
      *> second reference, made after the run-time clock has visibly
      *> advanced (line 4), returns the identical 21 characters (a
      *> value read from the run-time clock fails it), and line 6
      *> that the instant denoted is not later than the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F4001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WC.
           02  WC-DATE  PIC 9(8).
           02  WC-HOUR  PIC 99.
           02  WC-MIN   PIC 99.
           02  WC-SEC   PIC 99.
           02  WC-HUN   PIC 99.
           02  WC-SIGN  PIC X.
           02  WC-OFFH  PIC 99.
           02  WC-OFFM  PIC 99.
       01  WC-D REDEFINES WC.
           02  WC-YEAR  PIC 9(4).
           02  WC-MON   PIC 99.
           02  WC-DAY   PIC 99.
           02  FILLER   PIC X(13).
       01  RT.
           02  RT-DATE  PIC 9(8).
           02  RT-HOUR  PIC 99.
           02  RT-MIN   PIC 99.
           02  RT-SEC   PIC 99.
           02  RT-HUN   PIC 99.
           02  RT-SIGN  PIC X.
           02  RT-OFFH  PIC 99.
           02  RT-OFFM  PIC 99.
       01  RT0          PIC X(21).
       01  WC2          PIC X(21).
       01  WC-T         PIC S9(15).
       01  RT-T         PIC S9(15).
       01  N            PIC 9(9).
       01  LEN          PIC 99.
       01  FIELDS-OK    PIC X VALUE "Y".
       01  OFFSET-OK    PIC X VALUE "Y".
       01  ADVANCED     PIC X VALUE "N".
       01  SAME-STAMP   PIC X VALUE "N".
       01  NOT-AFTER    PIC X VALUE "N".
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION WHEN-COMPILED TO WC.
           COMPUTE LEN = FUNCTION LENGTH (FUNCTION WHEN-COMPILED).
           MOVE LEN TO LEN-E
           DISPLAY "LENGTH " LEN-E.
           IF WC-DATE NOT NUMERIC OR WC-HOUR NOT NUMERIC
              OR WC-MIN NOT NUMERIC OR WC-SEC NOT NUMERIC
              OR WC-HUN NOT NUMERIC OR WC-OFFH NOT NUMERIC
              OR WC-OFFM NOT NUMERIC
               MOVE "N" TO FIELDS-OK
           ELSE
               IF WC-MON < 1 OR WC-MON > 12
                  OR WC-DAY < 1 OR WC-DAY > 31
                  OR WC-HOUR > 23 OR WC-MIN > 59
                  OR WC-SEC > 59 OR WC-OFFM > 59
                   MOVE "N" TO FIELDS-OK
               END-IF
           END-IF.
           DISPLAY "FIELDS " FIELDS-OK.
           IF WC-SIGN = "-"
               IF WC-OFFH > 12
                   MOVE "N" TO OFFSET-OK
               END-IF
           ELSE
               IF WC-SIGN = "+"
                   IF WC-OFFH > 13
                       MOVE "N" TO OFFSET-OK
                   END-IF
               ELSE
                   IF WC-SIGN = "0"
                       IF WC-OFFH NOT = 0 OR WC-OFFM NOT = 0
                           MOVE "N" TO OFFSET-OK
                       END-IF
                   ELSE
                       MOVE "N" TO OFFSET-OK
                   END-IF
               END-IF
           END-IF.
           DISPLAY "OFFSET " OFFSET-OK.
      * Wait, boundedly, until the run-time clock moves on.
           MOVE FUNCTION CURRENT-DATE TO RT0.
           MOVE RT0 TO RT.
           PERFORM VARYING N FROM 1 BY 1
                   UNTIL N > 100000000 OR RT (1:16) NOT = RT0 (1:16)
               MOVE FUNCTION CURRENT-DATE TO RT
           END-PERFORM.
           IF RT (1:16) NOT = RT0 (1:16)
               MOVE "Y" TO ADVANCED
           END-IF.
           DISPLAY "CLOCK ADVANCED " ADVANCED.
           MOVE FUNCTION WHEN-COMPILED TO WC2.
           IF WC2 = WC
               MOVE "Y" TO SAME-STAMP
           END-IF.
           DISPLAY "SAME STAMP " SAME-STAMP.
      * Both stamps as hundredths of a second, Greenwich time.
           IF FIELDS-OK = "Y" AND OFFSET-OK = "Y"
               COMPUTE WC-T = FUNCTION INTEGER-OF-DATE (WC-DATE)
                   * 8640000 + WC-HOUR * 360000 + WC-MIN * 6000
                   + WC-SEC * 100 + WC-HUN
               COMPUTE RT-T = FUNCTION INTEGER-OF-DATE (RT-DATE)
                   * 8640000 + RT-HOUR * 360000 + RT-MIN * 6000
                   + RT-SEC * 100 + RT-HUN
               IF WC-SIGN = "+"
                   COMPUTE WC-T = WC-T - WC-OFFH * 360000
                       - WC-OFFM * 6000
               END-IF
               IF WC-SIGN = "-"
                   COMPUTE WC-T = WC-T + WC-OFFH * 360000
                       + WC-OFFM * 6000
               END-IF
               IF RT-SIGN = "+"
                   COMPUTE RT-T = RT-T - RT-OFFH * 360000
                       - RT-OFFM * 6000
               END-IF
               IF RT-SIGN = "-"
                   COMPUTE RT-T = RT-T + RT-OFFH * 360000
                       + RT-OFFM * 6000
               END-IF
               IF WC-T NOT > RT-T
                   MOVE "Y" TO NOT-AFTER
               END-IF
           END-IF.
           DISPLAY "COMPILED NOT AFTER RUN " NOT-AFTER.
           EXIT PROGRAM.
       END PROGRAM G85F4001.
