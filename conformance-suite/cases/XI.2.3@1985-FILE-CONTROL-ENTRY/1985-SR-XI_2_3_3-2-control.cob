      *>--- conformance-case
      *> id: 1985-SR-XI_2_3_3-2-control
      *> rules: [1985-SR-XI.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR2: "Since file-name-1 represents a sort or
      *> merge file, only the ASSIGN clause is permitted to follow
      *> file-name-1 in the FILE-CONTROL paragraph." The program
      *> without the violation; the control of 1985-SR-XI_2_3_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "R85YDC1.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
