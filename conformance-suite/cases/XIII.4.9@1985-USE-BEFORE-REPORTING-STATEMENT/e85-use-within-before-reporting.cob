      *>--- conformance-case
      *> id: e85-use-within-before-reporting
      *> rules: [1985-GR-XIII.4.9.4-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.4 GR5: "Within a USE procedure, there must not
      *> be the execution of any statement that would cause the
      *> execution of a USE procedure that had previously been invoked
      *> and had not yet returned control to the invoking routine."
      *> Another USE procedure may be invoked there: the USE BEFORE
      *> REPORTING procedure of the detail group reads F to its end,
      *> the USE AFTER ERROR procedure of F runs and returns to the
      *> statement after the READ, and the GENERATE statement goes on.
      *> A compiler that loses the return shows no line REPORTING OUT
      *> or GENERATED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85A19.DAT".
           SELECT P ASSIGN TO "E85A19.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
       FD  P REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "BODY".
       REPORT SECTION.
       RD  RP.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(4) SOURCE IS W.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DET.
       D1-P.
           DISPLAY "REPORTING IN".
           READ F.
           DISPLAY "REPORTING READ " F-R.
           READ F.
           DISPLAY "REPORTING OUT".
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D2-P.
           DISPLAY "USE F".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "ONE1" TO F-R.
           WRITE F-R.
           CLOSE F.
           OPEN INPUT F.
           OPEN OUTPUT P.
           INITIATE RP.
           GENERATE DET.
           DISPLAY "GENERATED".
           TERMINATE RP.
           CLOSE F P.
           STOP RUN.
