      *>--- conformance-case
      *> id: pb7873_rolled_total_common_repetition
      *> rules: [GR-13.18.54.4-8, 2002-GR-13.16.52.3-8,
      *>     2014-GR-13.18.54.3-8]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and the structure
      *> of that file's records is the implementor's (§2002:13.3.4.3
      *> GR4).
      *> kb/Work PB7873. §2023:13.18.54.4 GR8 b (§2002:13.16.52.3 GR8,
      *> §2014:13.18.54.3 GR8): a rolled total is formed at "the
      *> highest level of repetition of the addend, excluding any
      *> OCCURS, multiple LINE, or multiple COLUMN clauses to which the
      *> addend and the entry containing the SUM clause are both
      *> subject." The operands are 1 to 8 in order (§2023:13.18.53.4
      *> GR4: "horizontally and then vertically").
      *> DL: CELL and its SUM are both subject to the OCCURS 2 of the
      *> LINE entry, so no total is formed over it: each line's total
      *> is the line's, 1 + 2 = 03 and 3 + 4 = 07.
      *> DM: the same with LINE PLUS 1 PLUS 1, a multiple LINE clause.
      *> DG: the same with an OCCURS 2 STEP 10 group of columns on one
      *> line: 03 after 1 2 and 07 after 3 4.
      *> D3: C3 is subject to lines, blocks and columns. The entry at
      *> columns 14 and 18 shares the lines and has its own two
      *> columns: the total is over the blocks, 1 + 3 = 04 and 2 + 4 =
      *> 06, then 5 + 7 = 12 and 6 + 8 = 14. The entry at column 22
      *> shares the lines only: 10 and 26.
      *> DX: the SUM entry is under another LINE entry with its own
      *> OCCURS 2. No clause is common, so the total is formed over the
      *> highest level of CO, its lines, and one occurrence of the sum
      *> counter takes each column: 1 + 3 = 04 and 2 + 4 = 06.
      *> Why it can fail: matching the lines of CELL with nothing and
      *> its columns with the lines of its SUM prints 04 and 06 in DL,
      *> DM and DG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7873A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7873a.txt".
           SELECT CHK ASSIGN TO "pb7873a.txt".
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
             03  CELL COLUMN 1 4 PIC 9 SOURCES A B C D.
             03  ROWT COLUMN 8 PIC 99 SUM CELL.
       01  DM TYPE DE.
           02  LINE PLUS 1 PLUS 1.
             03  CM COLUMN 1 4 PIC 9 SOURCES A B C D.
             03  COLUMN 8 PIC 99 SUM CM.
       01  DG TYPE DE LINE PLUS 1.
           02  OCCURS 2 STEP 10.
             03  CG COLUMN 1 4 PIC 9 SOURCES A B C D.
             03  COLUMN 7 PIC 99 SUM CG.
       01  D3 TYPE DE.
           02  LINE PLUS 1 OCCURS 2.
             03  OCCURS 2 STEP 6.
               04  C3 COLUMN 1 3 PIC 9
                     SOURCES A B C D E F H K.
             03  COLUMN 14 18 PIC 99 SUM C3.
             03  COLUMN 22 PIC 99 SUM C3.
       01  DX TYPE DE.
           02  LINE PLUS 1 OCCURS 2.
             03  CO COLUMN 1 4 PIC 9 SOURCES A B C D.
           02  LINE PLUS 1 OCCURS 2.
             03  COLUMN 1 PIC 99 SUM CO.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DL.
           GENERATE DM.
           GENERATE DG.
           GENERATE D3.
           GENERATE DX.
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
