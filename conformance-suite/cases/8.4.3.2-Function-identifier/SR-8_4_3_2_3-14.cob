      *>--- conformance-case
      *> id: SR-8_4_3_2_3-14
      *> rules: [SR-8.4.3.2.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR14 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.2.3 SR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FIRSTBIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 1(8) USAGE BIT.
       01 R PIC 9.
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
           IF P(1:1) = B"1"
               MOVE 1 TO R
           ELSE
               MOVE 0 TO R
           END-IF
           GOBACK.
       END FUNCTION FIRSTBIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FIRSTBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC 1(8) USAGE BIT VALUE B"10100000".
       01 BT.
          05 BE PIC 1(8) USAGE BIT OCCURS 2 TIMES.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE B"00000000" TO BE (1)
           MOVE B"10000000" TO BE (2)
           COMPUTE N = FUNCTION FIRSTBIT(BE (2))
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION FIRSTBIT(BE (1))
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION FIRSTBIT(BV)
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINPROG.
