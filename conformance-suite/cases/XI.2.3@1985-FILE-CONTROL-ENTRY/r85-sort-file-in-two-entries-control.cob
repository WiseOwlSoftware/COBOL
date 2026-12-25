      *>--- conformance-case
      *> id: r85-sort-file-in-two-entries-control
      *> rules: [1985-SR-XI.2.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file described in the
      *> Data Division must be specified only once in the FILE-CONTROL
      *> paragraph." The program without the violation; the control of
      *> r85-sort-file-in-two-entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YAC1.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
