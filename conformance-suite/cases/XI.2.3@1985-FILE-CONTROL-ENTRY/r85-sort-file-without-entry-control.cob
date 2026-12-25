      *>--- conformance-case
      *> id: r85-sort-file-without-entry-control
      *> rules: [1985-SR-XI.2.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file described in the
      *> Data Division must be specified only once in the FILE-CONTROL
      *> paragraph." The program without the violation; the control of
      *> r85-sort-file-without-entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YBC1.TMP".
           SELECT SR2 ASSIGN TO "R85YBC2.TMP".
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
