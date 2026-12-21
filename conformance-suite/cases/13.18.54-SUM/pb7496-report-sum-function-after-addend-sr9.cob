      *>--- conformance-case
      *> id: pb7496-report-sum-function-after-addend-sr9
      *> rules: [SR-13.18.54.3-9]
      *> source-format: fixed
      *>---
      *> kb/Work PB7496 - §2023:13.18.54.3 SR9: "Within a report description
      *> entry, if the keyword SUM is preceded by the keyword FUNCTION, SUM
      *> is a reference to the SUM intrinsic function. Otherwise, SUM refers
      *> to the report writer SUM clause" - even with REPOSITORY FUNCTION SUM
      *> INTRINSIC.  From 2014 (§2014:13.18.54.2 SR9) the second SUM is the
      *> clause, and (WB WC) is no arithmetic expression, so the entry is
      *> refused; the compiler names SR9 (COBOL7933).  COBOL 2002 has no SR9:
      *> there the same text is the function (pb7496_sum_function_after_addend).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7496SUMSR9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7496sumsr9.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA      PIC 9(3)  VALUE 1.
       01  WB      PIC 9(3)  VALUE 10.
       01  WC      PIC 9(3)  VALUE 100.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SUM WA SUM (WB WC).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
