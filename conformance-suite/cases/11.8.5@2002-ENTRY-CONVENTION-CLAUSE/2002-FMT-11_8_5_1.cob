      *>--- conformance-case
      *> id: 2002-FMT-11_8_5_1
      *> rules: [2002-FMT-11.8.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.1 (ENTRY-CONVENTION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 11.8.5.3 GR2: The meaning of the entry convention
      *> specified by entry-convention-name-1 is implementor-defined;
      *> the default convention is implementor-defined except naming;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR2 'The meaning of the entry convention specified by
      *> entry-convention-name-1 is implementor-defined' leaves open
      *> which names exist and what they mean. 2002 names no standard
      *> convention, so COBOL need not be accepted (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-44); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ECTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM PIC 9(3) VALUE 5.
000600 01 WS-ED PIC ZZ9.
000700 PROCEDURE DIVISION.
000800     CALL "ECSUB" USING WS-NUM
000900     MOVE WS-NUM TO WS-ED
001000     DISPLAY "NUM=" WS-ED
001100     STOP RUN.
001200 IDENTIFICATION DIVISION.
001300 PROGRAM-ID. ECSUB.
001400 DATA DIVISION.
001500 WORKING-STORAGE SECTION.
001600 01 WS-ED2 PIC ZZ9.
001700 LINKAGE SECTION.
001800 01 LK-NUM PIC 9(3).
001900 PROCEDURE DIVISION USING LK-NUM.
002000     ADD 10 TO LK-NUM
002100     MOVE LK-NUM TO WS-ED2
002200     DISPLAY "SUB=" WS-ED2
002300     EXIT PROGRAM.
002400 END PROGRAM ECSUB.
002500 END PROGRAM ECTEST.
