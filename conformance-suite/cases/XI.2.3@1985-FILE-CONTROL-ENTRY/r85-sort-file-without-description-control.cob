      *>--- conformance-case
      *> id: r85-sort-file-without-description-control
      *> rules: [1985-SR-XI.2.3.3-1, 2002-SR-12.3.4.2-3,
      *>    2014-SR-12.4.4.2-3, SR-12.4.5.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file specified in the
      *> SELECT clause must have a sort-merge file description entry in
      *> the Data Division of the same program." The program without
      *> the violation; the control of
      *> r85-sort-file-without-description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YCC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YCC1.TMP".
           SELECT SR2 ASSIGN TO "R85YCC2.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       SD  SR2.
       01  SR2-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
