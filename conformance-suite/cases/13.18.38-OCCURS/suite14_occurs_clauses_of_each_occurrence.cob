      *>--- conformance-case
      *> id: suite14_occurs_clauses_of_each_occurrence
      *> rules: [GR-13.18.38.4-1, 2014-GR-8.5.1-p1, 2014-DOC-A.3-17,
      *>    2014-GR-13.18.38.3-1, 2014-GR-13.18.60.3-10,
      *>    2014-FMT-13.18.38.1]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-23, A.4.4]
      *> source-format: fixed
      *>---
      *> Every clause of an entry with an OCCURS clause applies to each
      *> occurrence (§2014:13.18.38.3 GR1, §2023:13.18.38.4 GR1), here
      *> the PICTURE and USAGE clauses of the items of dynamic-capacity
      *> tables. Each occurrence holds a value of its own: -5 is added to
      *> -9, and -300 is subtracted from -1. All the occurrences of a
      *> table have one size; the size itself is the implementor's and is
      *> not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OCCU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 P  PIC S9(3) PACKED-DECIMAL OCCURS DYNAMIC FROM 3 TO 9.
       01 G2.
          05 B  PIC S9(4) BINARY OCCURS DYNAMIC FROM 3 TO 9.
       01 G3.
          05 D  PIC 9(3) OCCURS DYNAMIC FROM 3 TO 9.
       01 E     PIC -999.
       01  D-E1 PIC ZZ9.
       01  D-E2 PIC ZZ9.
       01  D-E3 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -5 TO P (1).
           MOVE 7 TO P (2).
           MOVE -9 TO P (3).
           ADD P (1) TO P (3).
           MOVE P (3) TO E.
           DISPLAY "P3=[" E "]".
           MOVE P (2) TO E.
           DISPLAY "P2=[" E "]".
           IF FUNCTION BYTE-LENGTH (P (2))
                   = FUNCTION BYTE-LENGTH (P (1))
               AND FUNCTION BYTE-LENGTH (P (3))
                   = FUNCTION BYTE-LENGTH (P (1))
               DISPLAY "P ONE SIZE"
           END-IF.
           MOVE -300 TO B (1).
           MOVE 1234 TO B (2).
           MOVE -1 TO B (3).
           SUBTRACT B (1) FROM B (3).
           MOVE B (3) TO E.
           DISPLAY "B3=[" E "]".
           IF FUNCTION BYTE-LENGTH (B (2))
                   = FUNCTION BYTE-LENGTH (B (1))
               AND FUNCTION BYTE-LENGTH (B (3))
                   = FUNCTION BYTE-LENGTH (B (1))
               DISPLAY "B ONE SIZE"
           END-IF.
           MOVE 1 TO D (1).
           MOVE 2 TO D (2).
           MOVE 3 TO D (3).
           MOVE D (1) TO D-E1
           MOVE D (2) TO D-E2
           MOVE D (3) TO D-E3
           DISPLAY "D=[" D-E1 "][" D-E2 "][" D-E3 "]".
           IF FUNCTION BYTE-LENGTH (D (2))
                   = FUNCTION BYTE-LENGTH (D (1))
               AND FUNCTION BYTE-LENGTH (D (3))
                   = FUNCTION BYTE-LENGTH (D (1))
               DISPLAY "D ONE SIZE"
           END-IF.
           STOP RUN.
