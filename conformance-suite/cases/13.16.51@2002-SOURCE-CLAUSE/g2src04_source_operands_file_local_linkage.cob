      *>--- conformance-case
      *> id: g2src04_source_operands_file_local_linkage
      *> rules: [2002-SR-13.16.51.2-4, 2014-SR-13.18.53.2-4,
      *>    SR-13.18.53.3-4, 2002-SR-13.16.51.2-3,
      *>    2014-SR-13.18.53.2-3, SR-13.18.53.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.51.2 SR4 - "Identifier-1 specifies a data item
      *>   defined in any section of the data division ... This same
      *>   syntax rule applies to any identifier appearing in
      *>   arithmetic-expression-1" (cite.py --check OK). This case takes
      *>   the sections the other 2002 witnesses do not: the file
      *>   section (DF-NAME, DF-QTY of the record of DATA-F), the
      *>   local-storage section (LS-NAME, LS-QTY) and the linkage
      *>   section (LK-NAME, LK-QTY, an argument of the caller). The
      *>   report lives in the contained program G2SRC04R, which has
      *>   all three sections. Each item appears once as identifier-1
      *>   (§2002:13.16.51.3 GR1, an implicit MOVE) and once inside an
      *>   arithmetic expression (GR2, an implicit COMPUTE). The report
      *>   file's layout on its medium is the implementor's, so it is not
      *>   read back: the program shows that it ran with every operand
      *>   accepted, and that the contained program's change to its
      *>   linkage item reaches the caller (LK-QTY := 41) => "A LNK041".
      *> Why it can fail: a SOURCE operand outside working-storage,
      *> communication or the report counters refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC06.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ARG.
           05  WS-NAME PIC X(3) VALUE "LNK".
           05  WS-QTY  PIC 9(3) VALUE 40.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G2SRC04R" USING WS-ARG
           DISPLAY "A " WS-ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC04R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-F ASSIGN TO "g2src04d.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PRT ASSIGN TO "g2src04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-F.
       01  DF-REC.
           05  DF-NAME PIC X(3).
           05  DF-QTY  PIC 9(3).
       FD  PRT REPORT IS R1.
       LOCAL-STORAGE SECTION.
       01  LS-NAME PIC X(3).
       01  LS-QTY  PIC 9(3).
       LINKAGE SECTION.
       01  LK-ARG.
           05  LK-NAME PIC X(3).
           05  LK-QTY  PIC 9(3).
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC X(3) SOURCE DF-NAME.
           03  COLUMN 5  PIC X(3) SOURCE LS-NAME.
           03  COLUMN 9  PIC X(3) SOURCE LK-NAME.
           03  COLUMN 13 PIC 9(4) SOURCE DF-QTY + 1.
           03  COLUMN 18 PIC 9(4) SOURCE LS-QTY * 2.
           03  COLUMN 23 PIC 9(4) SOURCE LK-QTY - 1.
       PROCEDURE DIVISION USING LK-ARG.
       SUB-P.
           OPEN OUTPUT DATA-F
           MOVE "FIL" TO DF-NAME
           MOVE 10 TO DF-QTY
           WRITE DF-REC
           CLOSE DATA-F
           OPEN INPUT DATA-F
           READ DATA-F END-READ
           MOVE "LOC" TO LS-NAME
           MOVE 20 TO LS-QTY
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DET
           MOVE 21 TO LS-QTY
           MOVE 41 TO LK-QTY
           GENERATE DET
           TERMINATE R1
           CLOSE PRT
           CLOSE DATA-F
           GOBACK.
       END PROGRAM G2SRC04R.
       END PROGRAM G2SRC06.
