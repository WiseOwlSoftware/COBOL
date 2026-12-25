      *>--- conformance-case
      *> id: r85-go-to-another-reporting-declarative
      *> rules: [1985-GR-XIII.4.9.4-3]
      *> flag: {kind: syntax, at: [85], why: "the clause and what it
      *>    conflicts with are written in the program"}
      *> control: r85-go-to-another-reporting-declarative-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.4 GR3: "Procedure-names associated with a USE
      *> BEFORE REPORTING statement may be referenced in a different
      *> declarative section or in a nondeclarative procedure only with a
      *> PERFORM statement." The procedure of D2 refers to a paragraph of
      *> D1, another declarative section, with GO TO; the control does it
      *> with PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H18.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  DE-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DE-1.
       D1-P.
           DISPLAY "PROCEDURE OF DE-1".
       D2 SECTION.
           USE BEFORE REPORTING DE-2.
       D2-P.
           DISPLAY "PROCEDURE OF DE-2".
<<         GO TO D1-P.
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-2.
           DISPLAY "RETURNED".
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
