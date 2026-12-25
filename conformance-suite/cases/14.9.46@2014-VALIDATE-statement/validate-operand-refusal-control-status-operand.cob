      *>--- conformance-case
      *> id: validate-operand-refusal-control-status-operand
      *> rules: [SR-14.9.50.3-1, SR-14.9.50.3-3, SR-14.9.50.3-4,
      *>     SR-14.9.50.3-5, 2014-SR-14.9.46.2-1, 2002-SR-14.8.46.2-1,
      *>     2014-SR-14.9.46.2-3, 2002-SR-14.8.46.2-3,
      *>     2014-SR-14.9.46.2-4, 2002-SR-14.8.46.2-4,
      *>     2014-SR-14.9.46.2-5, 2002-SR-14.8.46.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11, A.4.14]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused VALIDATE operands of ISO
      *> 14.9.50.3 SR1 and SR3 to SR5: the operands are working-storage
      *> items that are not reference-modified, of level other than 66,
      *> without ANY LENGTH, and no VALIDATE-STATUS entry inside an
      *> operand refers to it or to its subordinates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALOK3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "C4VALOK3.rpt".
           SELECT LIN ASSIGN TO "C4VALOK3.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS RP.
       FD LIN LINAGE IS 10 LINES.
       01 LREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WA PIC X(5) VALUE "ABCDE".
       01 W PIC 9 VALUE 1.
       01 G.
          05 G1 PIC X(3) VALUE "ABC".
       66 RN RENAMES G1.
       01 REC1 VALIDATE-STATUS "E" WHEN ERROR FOR A1.
          05 A1 PIC 9 VALUE 1.
       01 REC2.
          05 A2 PIC 9 VALUE 2.
       01 M2 PIC X
              VALIDATE-STATUS "E" WHEN ERROR FOR A2.
       01 REC3.
          05 A3 PIC 9 VALUE 3.
       01 M3 PIC X
              VALIDATE-STATUS "E" WHEN ERROR FOR REC3.
       REPORT SECTION.
       RD RP PAGE LIMIT 10 LINES.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 SOURCE W.
          05 RGI COLUMN 5 PIC 9 SUM W.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE A1.
           VALIDATE REC2.
<<         VALIDATE REC3.
           VALIDATE WA.
           CALL "C4VALOK3I" USING WA.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALOK3I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IW PIC X VALUE "I".
       LINKAGE SECTION.
       01 K PIC X ANY LENGTH.
       PROCEDURE DIVISION USING K.
       P1.
           VALIDATE IW.
           EXIT PROGRAM.
       END PROGRAM C4VALOK3I.
       END PROGRAM C4VALOK3.
