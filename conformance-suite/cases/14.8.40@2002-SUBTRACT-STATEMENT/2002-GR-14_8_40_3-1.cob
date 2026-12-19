      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-1
      *> rules: [2002-GR-14.8.40.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.3 GR1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SUBT1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 A PIC S999 SIGN LEADING SEPARATE VALUE 10.
000600 01 B PIC S999 SIGN LEADING SEPARATE VALUE 5.
000700 01 C PIC S999 SIGN LEADING SEPARATE VALUE 100.
       01  A-E PIC +999.
       01  C-E PIC +999.
000800 PROCEDURE DIVISION.
000900     SUBTRACT A B 3 FROM A C.
           MOVE A TO A-E
001000     DISPLAY A-E.
           MOVE C TO C-E
001100     DISPLAY C-E.
001200     STOP RUN.
