      *>--- conformance-case
      *> id: e85-use-reporting-nondeclarative-reference
      *> rules: [1985-GR-XIII.4.9.4-2]
      *> flag: {kind: syntax, at: [85], why: "the reference to a nondeclarative procedure is found from the names of the program alone"}
      *> control: e85-use-reporting-nondeclarative-reference-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.4 GR2: "Within a declarative procedure, there
      *> must be no reference to any nondeclarative procedures." The
      *> USE BEFORE REPORTING procedure PERFORMs N1, a paragraph of the
      *> nondeclarative part. The line marked << is the violation; the
      *> control e85-use-reporting-nondeclarative-reference-control has
      *> a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85DAF.PRT".
       DATA DIVISION.
       FILE SECTION.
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
<<         PERFORM N1.
           GO TO D1-X.
       D1-Q.
           DISPLAY "DECLARATIVE PARAGRAPH".
       D1-X.
           EXIT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT P.
           INITIATE RP.
           GENERATE DET.
           DISPLAY "GENERATED".
           TERMINATE RP.
           CLOSE P.
           STOP RUN.
       N1.
           DISPLAY "NONDECLARATIVE PARAGRAPH".
