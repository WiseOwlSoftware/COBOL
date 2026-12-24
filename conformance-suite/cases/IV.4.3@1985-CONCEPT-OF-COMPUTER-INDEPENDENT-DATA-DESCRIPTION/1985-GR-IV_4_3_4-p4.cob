      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_4-p4
      *> rules: [1985-GR-IV.4.3.4-p4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.4 p4 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.4-p4: the size of an elementary or group item
      * is its number of standard data format characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ITMSIZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  GA            PIC X(2) VALUE "AB".
           05  GN            PIC 9(3) VALUE 123.
           05  GE            PIC ZZ9.99 VALUE "  4.50".
       01  OUT-X             PIC X(14).
       01  N                 PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION LENGTH(G).
           MOVE N TO N-E
           DISPLAY "LEN-G=" N-E.
           COMPUTE N = FUNCTION LENGTH(GE).
           MOVE N TO N-E
           DISPLAY "LEN-GE=" N-E.
           MOVE G TO OUT-X.
           DISPLAY "[" OUT-X "]".
           STOP RUN.
