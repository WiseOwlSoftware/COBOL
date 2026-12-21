      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-3
      *> rules: [2002-GR-14.8.39.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.39.3 GR3 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 GE PIC X OCCURS 0 TO 3 DEPENDING ON N.
       01 S1 PIC X(6) VALUE "AB-C*D".
       01 R PIC X(10).
       PROCEDURE DIVISION.
      *> a) a zero-length sending operand is ignored
           MOVE ALL "." TO R
           STRING "<" G S1 ">" DELIMITED BY SIZE INTO R
           DISPLAY "A[" R "]"
      *> c) a zero-length delimiter: the whole sender moves
           MOVE ALL "." TO R
           STRING S1 DELIMITED BY G "|" DELIMITED BY SIZE INTO R
           DISPLAY "C[" R "]"
      *> b) a delimiter that is not zero-length stops the move
           MOVE 1 TO N
           MOVE "*" TO G
           MOVE ALL "." TO R
           STRING S1 DELIMITED BY G "|" DELIMITED BY SIZE INTO R
           DISPLAY "B[" R "]"
      *> a) via 8.5.4 item 3: ANY LENGTH bound to a zero-length
      *> argument passed by content
           MOVE 0 TO N
           CALL "ALSUB" USING BY CONTENT G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2 PIC X(4) VALUE "AB-C".
       01 R2 PIC X(8).
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE ALL "." TO R2
           STRING "<" P S2 ">" DELIMITED BY SIZE INTO R2
           DISPLAY "P[" R2 "]"
           EXIT PROGRAM.
       END PROGRAM ALSUB.
       END PROGRAM STRZL.
