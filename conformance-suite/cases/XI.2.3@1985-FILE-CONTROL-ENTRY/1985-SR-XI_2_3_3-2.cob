      *>--- conformance-case
      *> id: 1985-SR-XI_2_3_3-2
      *> rules: [1985-SR-XI.2.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XI_2_3_3-2-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR2: "Since file-name-1 represents a sort or
      *> merge file, only the ASSIGN clause is permitted to follow
      *> file-name-1 in the FILE-CONTROL paragraph." The ORGANIZATION
      *> clause follows the ASSIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YDF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SRT ASSIGN TO "R85YDF1.TMP" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
