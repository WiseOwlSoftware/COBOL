      *>--- conformance-case
      *> id: g2sum04_reset_type_qualified_refmod
      *> rules: [2002-SR-13.16.52.2-7, 2002-SR-13.16.55.2-10,
      *>    2014-SR-13.18.57.2-10, 2014-SR-13.18.54.2-8,
      *>    SR-13.18.54.3-8, SR-13.18.57.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR7 - "Data-name-3 may be qualified and
      *>   reference modified" (cite.py --check OK): SUM ... RESET ON
      *>   CX OF GRP(3:2), the INTERMEDIATE of three CONTROL operands
      *>   on the same base item, in the minor footing (a lower level).
      *> §2002:13.16.55.2 SR10 - "Data-name-1 and data-name-2 may be
      *>   qualified and reference modified" (cite.py --check OK):
      *>   TYPE CH CX OF GRP(1:2) / CX OF GRP(5:2) (data-name-1) and
      *>   TYPE CF CX OF GRP(5:2) / (3:2) / (1:2) (data-name-2), each
      *>   the same as one CONTROL operand.
      *> CX is declared twice (GRP and OTHER-GRP), so the qualifier is
      *> required. The three operands share one base item, so only the
      *> reference modification tells them apart. The program shows that
      *> the report was produced with every qualified, reference-modified
      *> operand accepted (both rules are syntax rules); the report file's
      *> layout on its medium is the implementor's, so it is not read
      *> back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2sum04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  GRP.
           05 CX      PIC X(6) VALUE SPACES.
       01  OTHER-GRP.
           05 CX      PIC X(6) VALUE "ZZZZZZ".
       01  WS-AMT  PIC 99    VALUE 0.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE CX OF GRP(1:2) CX OF GRP(3:2)
                            CX OF GRP(5:2).
       01  TYPE CH CX OF GRP(1:2) LINE PLUS 1.
           02 COLUMN 1  PIC X(4) VALUE "HMJ=".
           02 COLUMN 5  PIC X(6) SOURCE CX OF GRP.
       01  TYPE CH CX OF GRP(5:2) LINE PLUS 1.
           02 COLUMN 1  PIC X(4) VALUE "HMN=".
           02 COLUMN 5  PIC X(6) SOURCE CX OF GRP.
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(4) VALUE "AMT=".
           02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       01  TYPE CF CX OF GRP(5:2) LINE PLUS 1.
           02 COLUMN 1  PIC X(4) VALUE "MIN=".
           02 COLUMN 5  PIC 999 SUM WS-AMT.
           02 COLUMN 9  PIC X(4) VALUE "RUN=".
           02 COLUMN 13 PIC 999 SUM WS-AMT RESET ON CX OF GRP(3:2).
           02 COLUMN 17 PIC X(2) VALUE "K=".
           02 COLUMN 19 PIC X(6) SOURCE CX OF GRP.
       01  TYPE CF CX OF GRP(3:2) LINE PLUS 1.
           02 COLUMN 1  PIC X(4) VALUE "MID=".
           02 COLUMN 5  PIC 999 SUM WS-AMT.
           02 COLUMN 9  PIC X(2) VALUE "K=".
           02 COLUMN 11 PIC X(6) SOURCE CX OF GRP.
       01  TYPE CF CX OF GRP(1:2) LINE PLUS 1.
           02 COLUMN 1  PIC X(4) VALUE "MAJ=".
           02 COLUMN 5  PIC 999 SUM WS-AMT.
           02 COLUMN 9  PIC X(2) VALUE "K=".
           02 COLUMN 11 PIC X(6) SOURCE CX OF GRP.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R-1
           MOVE "AA1111" TO CX OF GRP MOVE 10 TO WS-AMT GENERATE DET-A
           MOVE "AA1122" TO CX OF GRP MOVE 20 TO WS-AMT GENERATE DET-A
           MOVE "AA2211" TO CX OF GRP MOVE 5 TO WS-AMT GENERATE DET-A
           MOVE "AA2211" TO CX OF GRP MOVE 7 TO WS-AMT GENERATE DET-A
           MOVE "BB1111" TO CX OF GRP MOVE 30 TO WS-AMT GENERATE DET-A
           MOVE "BB1111" TO CX OF GRP MOVE 40 TO WS-AMT GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "DONE"
           STOP RUN.
