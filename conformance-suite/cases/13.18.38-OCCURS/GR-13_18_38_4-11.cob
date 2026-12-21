      *>--- conformance-case
      *> id: GR-13_18_38_4-11
      *> rules: [GR-13.18.38.4-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR11 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCRPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  J  PIC X(4) JUSTIFIED RIGHT OCCURS 3 TIMES.
           05  N  PIC 9(3) VALUE 7 OCCURS 3 TIMES.
           05  B  PIC ZZ9 BLANK WHEN ZERO OCCURS 3 TIMES.
           05  S  PIC S9 SIGN LEADING SEPARATE OCCURS 2 TIMES.
       01  N-E1 PIC ZZ9.
       01  N-E2 PIC ZZ9.
       01  N-E3 PIC ZZ9.
       01  S-E1 PIC +9.
       PROCEDURE DIVISION.
           MOVE "AB" TO J(1) J(3)
           DISPLAY "[" J(1) "][" J(3) "]"
           MOVE N (1) TO N-E1
           MOVE N (2) TO N-E2
           MOVE N (3) TO N-E3
           DISPLAY N-E1 "," N-E2 "," N-E3
           MOVE 0 TO B(2)
           MOVE 5 TO B(3)
           DISPLAY "[" B(2) "][" B(3) "]"
           MOVE -3 TO S(2)
           MOVE S (2) TO S-E1
           DISPLAY "[" S-E1 "]"
           STOP RUN.
