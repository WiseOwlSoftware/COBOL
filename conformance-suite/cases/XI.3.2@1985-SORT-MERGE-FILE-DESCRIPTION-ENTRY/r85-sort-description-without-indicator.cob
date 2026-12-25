      *>--- conformance-case
      *> id: r85-sort-description-without-indicator
      *> rules: [1985-SR-XI.3.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-sort-description-without-indicator-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.3 SR1: "The level indicator SD identifies the
      *> beginning of the sort-merge file description entry and must
      *> precede file-name-1." The entry of SRT has no level indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YHF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YHF1.TMP".
       DATA DIVISION.
       FILE SECTION.
<<     SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
