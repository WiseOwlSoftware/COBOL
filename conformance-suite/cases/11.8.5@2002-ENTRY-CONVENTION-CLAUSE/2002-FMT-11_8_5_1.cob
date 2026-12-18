      *>--- conformance-case
      *> id: 2002-FMT-11_8_5_1
      *> rules: [2002-FMT-11.8.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.1 (ENTRY-CONVENTION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Under ISO/IEC 1989:2002, is COBOL a standard-defined
      *> entry-convention-name that every conforming compiler must
      *> accept, or is the set of valid names implementor-defined,
      *> leaving ENTRY-CONVENTION IS COBOL undefined in 2002? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ECTEST.
000300 OPTIONS.
000400     ENTRY-CONVENTION IS COBOL.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01 WS-NUM PIC 9(3) VALUE 5.
000800 PROCEDURE DIVISION.
000900     CALL "ECSUB" USING WS-NUM
001000     DISPLAY "NUM=" WS-NUM
001100     STOP RUN.
001200 IDENTIFICATION DIVISION.
001300 PROGRAM-ID. ECSUB.
001400 DATA DIVISION.
001500 LINKAGE SECTION.
001600 01 LK-NUM PIC 9(3).
001700 PROCEDURE DIVISION USING LK-NUM.
001800     ADD 10 TO LK-NUM
001900     DISPLAY "SUB=" LK-NUM
002000     EXIT PROGRAM.
002100 END PROGRAM ECSUB.
002200 END PROGRAM ECTEST.
