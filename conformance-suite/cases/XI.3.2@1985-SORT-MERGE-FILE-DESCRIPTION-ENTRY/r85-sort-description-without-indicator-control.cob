      *>--- conformance-case
      *> id: r85-sort-description-without-indicator-control
      *> rules: [1985-SR-XI.3.2.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.3 SR1: "The level indicator SD identifies the
      *> beginning of the sort-merge file description entry and must
      *> precede file-name-1." The program without the violation; the
      *> control of r85-sort-description-without-indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YHC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YHC1.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
