      *>--- conformance-case
      *> id: suite14_format_of_the_operand
      *> rules: [GR-13.18.24.4-2, 2014-GR-13.18.24.3-2,
      *>    2002-GR-13.16.22.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR2c (§2014:13.18.24.3 GR2c): without a
      *> record description entry, the entry selected is that of
      *> the FROM identifier for a WRITE, an implicit one, PIC
      *> X(n), for an alphanumeric literal, and that of the INTO
      *> identifier for a READ. GR8: for the medium the sign of a
      *> selected item is SIGN IS LEADING SEPARATE, and GR9: a READ
      *> gives the internal representation. No item here has a
      *> separate sign. A second file without the FORMAT clause
      *> reads what stands on the medium. For the group and for the
      *> numeric item the last sign before the digit 7 is the sign
      *> of the value, the characters of the literal stand there as
      *> they are, and the READ gives each value back.
      *> A compiler that takes no entry writes the internal form,
      *> in which no sign stands before the digit, and one that
      *> takes the entry of an earlier statement writes something
      *> else for the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14fmo.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "s14fmo.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
       01  B-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  G-OUT.
           05  G-T PIC X(2) VALUE "GR".
           05  G-N PIC S9(3) VALUE -7.
       01  G-IN.
           05  H-T PIC X(2).
           05  H-N PIC S9(3).
       01  N-OUT PIC S9(3) VALUE 7.
       01  N-IN PIC S9(3).
       01  L-IN PIC X(5).
       01  M PIC X(80).
       01  I PIC 99.
       01  S PIC X.
       01  FOUND PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM G-OUT
           WRITE FILE F FROM N-OUT
           WRITE FILE F FROM "LIT-7"
           CLOSE F
           OPEN INPUT F
           READ F INTO G-IN AT END DISPLAY "NO RECORD" END-READ
           READ F INTO N-IN AT END DISPLAY "NO RECORD" END-READ
           READ F INTO L-IN AT END DISPLAY "NO RECORD" END-READ
           CLOSE F
           IF H-T = "GR" AND H-N = -7 AND N-IN = 7
               DISPLAY "INTO AS WRITTEN " L-IN
           ELSE
               DISPLAY "INTO OTHER VALUES " L-IN
           END-IF
           OPEN INPUT B
           PERFORM LOOK-P 2 TIMES
           MOVE SPACES TO B-REC
           READ B AT END DISPLAY "NO RECORD" END-READ
           MOVE 0 TO I
           MOVE B-REC TO M
           INSPECT M TALLYING I FOR ALL "LIT-7"
           IF I = 1
               DISPLAY "LITERAL"
           ELSE
               DISPLAY "NO LITERAL"
           END-IF
           CLOSE B
           STOP RUN.
       LOOK-P.
           MOVE SPACES TO B-REC
           READ B AT END DISPLAY "NO RECORD" END-READ
           MOVE B-REC TO M
           MOVE "N" TO FOUND
           MOVE "?" TO S
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 80
               IF M (I:1) = "+" OR M (I:1) = "-"
                   MOVE M (I:1) TO S
               END-IF
               IF M (I:1) = "7" AND FOUND = "N"
                   MOVE "Y" TO FOUND
                   DISPLAY S " BEFORE 7"
               END-IF
           END-PERFORM.
