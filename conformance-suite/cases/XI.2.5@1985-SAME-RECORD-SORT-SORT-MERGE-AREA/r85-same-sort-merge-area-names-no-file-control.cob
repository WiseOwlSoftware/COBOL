      *>--- conformance-case
      *> id: r85-same-sort-merge-area-names-no-file-control
      *> rules: [1985-SR-XI.2.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR1: "Each file-name specified in the SAME
      *> RECORD/SORT/SORT-MERGE AREA clause must be specified in the
      *> FILE-CONTROL paragraph of the same program." The program
      *> without the violation; the control of
      *> r85-same-sort-merge-area-names-no-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85YFC1.DAT".
           SELECT SRT ASSIGN TO "R85YFC2.TMP".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR SRT F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
