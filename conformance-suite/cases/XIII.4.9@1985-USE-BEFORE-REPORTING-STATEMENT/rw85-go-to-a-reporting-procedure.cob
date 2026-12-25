      *>--- conformance-case
      *> id: rw85-go-to-a-reporting-procedure
      *> rules: [1985-GR-XIII.4.9.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the GO TO statement and the section of its
      *>    procedure-name are in the source"}
      *> control: rw85-reporting-procedure-performed-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.9.4 GR3: "Procedure-names associated with a USE
      *> BEFORE REPORTING statement may be referenced in a different
      *> declarative section or in a nondeclarative procedure only with
      *> a PERFORM statement." The marked line is a GO TO statement in
      *> a nondeclarative procedure. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RU01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RU01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING DE-1.
       D-1-P.
           DISPLAY "REPORTING PROCEDURE".
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           DISPLAY "GENERATED".
<<         GO TO D-1-P.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "CLOSED".
           STOP RUN.
