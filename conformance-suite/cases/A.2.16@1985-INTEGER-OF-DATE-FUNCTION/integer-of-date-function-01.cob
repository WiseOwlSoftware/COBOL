      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5130_integer_date_year_10000_85
      *> rules: [1989-AR-A.2.16.3-1, 1989-AR-A.2.17.3-1, 1989-AR-A.2.12.3-1, 1989-AR-A.2.13.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5130 - the 1989 intrinsic function module bounds
      *> the year of the integer date conversions BELOW only.
      *>
      *> §1989:A.2.16.3 AR1 a. (cite.py --check): YYYY "must be an
      *> integer greater than 1600"; §1989:A.2.17.3 AR1 the same for
      *> INTEGER-OF-DAY; §1989:A.2.12.3 AR1 and §1989:A.2.13.3 AR1:
      *> argument-1 "is a positive integer that represents a number
      *> of days succeeding December 31, 1600"; §1989:A.2.16.4: the
      *> value is "the number of days the date represented by
      *> argument-1 succeeds December 31, 1600". No upper bound.
      *> Derivation: 1601 through 10000 is 8,400 years, 21 cycles of
      *> 146,097 days, so 10000-12-31 is day 3,068,037; 10000 is a
      *> leap year, so 9999-12-31 is day 3,067,671 (§2023:15.5.2's
      *> figure) and 10000-01-01 is day 3,067,672. Each line fails
      *> if the year is capped at 9999 (it shows 0) or a leading
      *> digit is dropped (00000101). From 2002 the year ends at
      *> 9999 (pb5130_integer_date_form_bounded).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5130A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE             PIC 9(9) VALUE 100000101.
       01  WS-DAYS             PIC 9(8).
       01  WS-W                PIC 9(9).
       01  WS-D8               PIC 9(8).
       01  WS-DAYS-E PIC ZZZZZZZ9.
       01  WS-W-E PIC ZZZZZZZZ9.
       01  WS-D8-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (16010101).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (99991231).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (WS-DATE).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (100001231).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DAY (10000001).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DAY (10000366).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-W = FUNCTION DATE-OF-INTEGER (3067672).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           COMPUTE WS-W = FUNCTION DAY-OF-INTEGER (3068037).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           COMPUTE WS-W = FUNCTION DATE-OF-INTEGER (3068037).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           COMPUTE WS-D8 = FUNCTION DAY-OF-INTEGER (3067672).
           MOVE WS-D8 TO WS-D8-E
           DISPLAY WS-D8-E.
           EXIT PROGRAM.
       END PROGRAM PB5130A.
      *>--- test
      *> id: 1989-GR-A_2_16_1-p1
      *> rules: [1989-GR-A.2.16.1-p1, 1989-FMT-A.2.16.2]
      *> accept: [85]
      *>---
      *> Also the accepted witness of §1989:A.2.16.2, the general format
      *> FUNCTION INTEGER-OF-DATE ( argument-1 ): each reference below writes that
      *> form (kb/Work PB5740).
      *> §1989:A.2.16.1 p1 (THE INTEGER-OF-DATE FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe integer-of-date-85: INTEGER-OF-DATE value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PINTEGE.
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
           COMPUTE I = FUNCTION INTEGER-OF-DATE(16010101).
           IF I = 1
               DISPLAY "OK   INTEGER-OF-DATE value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DATE value 1"
           END-IF.
           COMPUTE I = FUNCTION INTEGER-OF-DATE(20000101).
           IF I = 145732
               DISPLAY "OK   INTEGER-OF-DATE value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DATE value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER-OF-DATE(20000101)
               7).
           IF I = 6
               DISPLAY "OK   INTEGER-OF-DATE is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-OF-DATE is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PINTEGE.
      *>--- test
      *> id: 1989-RV-A_2_16_4-1
      *> rules: [1989-RV-A.2.16.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.16.4 RV1 (THE INTEGER-OF-DATE FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IODTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W PIC 9(6).
       01  W-E PIC ZZZZZ9.
000600 PROCEDURE DIVISION.
000700 P1.
000800     COMPUTE W = FUNCTION INTEGER-OF-DATE (16010101).
           MOVE W TO W-E
000900     DISPLAY W-E.
001000     COMPUTE W = FUNCTION INTEGER-OF-DATE (16020101).
           MOVE W TO W-E
001100     DISPLAY W-E.
001200     EXIT PROGRAM.
       END PROGRAM IODTEST.
