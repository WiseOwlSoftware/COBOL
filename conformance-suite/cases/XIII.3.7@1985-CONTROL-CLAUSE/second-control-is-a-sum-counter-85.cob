      *>--- conformance-case
      *> id: second-control-is-a-sum-counter-85
      *> rules: [1985-SR-XIII.3.7.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: second-control-is-a-sum-counter-85-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.7.3 SR1: "Data-name-1 must not be defined in
      *> the Report Section." The first data-name of the CONTROL
      *> clause is that of an item of the Working-Storage Section,
      *> the second one is that of a sum counter. Fails if a compiler
      *> checks only the first data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CTF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607CTF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-B PIC 99 VALUE 8.
       REPORT SECTION.
<<     RD  R1 CONTROLS ARE WS-A RS-SUM.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-B.
       01  CF-1 TYPE CF WS-A LINE PLUS 1.
           02  RS-SUM COLUMN 1 PIC 9(4) SUM WS-B.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
