      *>--- conformance-case
      *> id: pb7873-rolled-total-levels-differ
      *> rules: [SR-13.18.54.3-4, 2002-SR-13.16.52.2-3,
      *>     2014-SR-13.18.54.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7873. §2023:13.18.54.3 SR4 d (§2002:13.16.52.2 SR3
      *> d, §2014:13.18.54.2 SR4 d): "The maximum number of repetitions
      *> of data-name-1 and the subject of the entry shall be equal at
      *> each corresponding level taken in order beginning with the
      *> lowest level of nesting." The lowest level of CELL is its
      *> three columns and that of its SUM entry the two lines:
      *> REFUSED, whatever level GR8 b would form the total at. The
      *> control, with two columns, is
      *> pb7873_rolled_total_common_repetition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7873B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7873b.txt".
           SELECT CHK ASSIGN TO "pb7873b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       01  C PIC 9 VALUE 3.
       01  D PIC 9 VALUE 4.
       01  E PIC 9 VALUE 5.
       01  F PIC 9 VALUE 6.
       01  H PIC 9 VALUE 7.
       01  K PIC 9 VALUE 8.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DE.
           02  LINE PLUS 1 OCCURS 2.
             03  CELL COLUMN 1 3 5 PIC 9 SOURCES A B C D E F.
             03  ROWT COLUMN 8 PIC 99 SUM CELL.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
