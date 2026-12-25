      *>--- conformance-case
      *> id: GR-14_6_10-2
      *> rules: [GR-14.6.10-2, GR-14.6.10-p2, 2014-GR-14.6.9-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.10 GR2 (§2014:14.6.9 GR2): when the sending and the
      *> receiving item "are described by the same data description
      *> entry, the result of the statement is the same as if the data
      *> items shared no part of their respective storage areas."
      *> The last line is STRING WS-A INTO WS-A from position 3: HEL of
      *> HELLO go to positions 3 to 5, HEHEL. A compiler that moves the
      *> characters in place, one at a time, takes the third from the
      *> position it has just written: HEHEH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 5.
       01 WS-TAB.
          05 WS-T PIC 9(2) OCCURS 2 TIMES.
       01  WS-N-E PIC ZZ9.
       01  WS-P PIC 9 VALUE 3.
       01  WS-T-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-A TO WS-A
           DISPLAY WS-A
           ADD WS-N TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MULTIPLY WS-N BY WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-N = WS-N + WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE 7 TO WS-T (1)
           ADD WS-T (1) TO WS-T (1)
           MOVE WS-T (1) TO WS-T-E1
           DISPLAY WS-T-E1
           STRING WS-A DELIMITED BY SIZE INTO WS-A
               WITH POINTER WS-P
           DISPLAY WS-A
           STOP RUN.
