      *>--- conformance-case
      *> id: e85-report-go-to-declarative-control
      *> rules: [1985-GR-XIII.4.8.4-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.8.4 GR3: "Procedure-names associated with a USE
      *> statement may be referenced in a different declarative section
      *> or in a nondeclarative procedure only with a PERFORM
      *> statement." D1-Q is a paragraph of the USE procedure of the
      *> report file F. A nondeclarative paragraph names it in a
      *> PERFORM statement, which returns. The control of
      *> e85-report-go-to-declarative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85GAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85GAC.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F REPORT IS RP.
       REPORT SECTION.
       RD  RP.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "USE PROCEDURE".
       D1-Q.
           DISPLAY "DECLARATIVE PARAGRAPH".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           INITIATE RP.
           GENERATE DET.
           TERMINATE RP.
           CLOSE F.
           PERFORM D1-Q.
       M2.
           DISPLAY "RETURNED".
           STOP RUN.
