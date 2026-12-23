      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-4
      *> rules: [2002-GR-8.5.2.4-4, 2014-GR-8.5.2.4-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BOOLFN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
       01  B4-X PIC X(4).
000500 01 B4 PIC 1(4).
000600 PROCEDURE DIVISION.
000700     MOVE FUNCTION BOOLEAN-OF-INTEGER (5, 4) TO B4
000750     MOVE B4 TO B4-X
000800     DISPLAY B4-X
000900     IF FUNCTION BOOLEAN-OF-INTEGER (5, 4) = B"0101"
001000         DISPLAY "CLASS BOOLEAN"
001100     ELSE
001200         DISPLAY "NOT BOOLEAN"
001300     END-IF
001400     STOP RUN.
