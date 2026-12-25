      *>--- conformance-case
      *> id: level-number-50-in-a-file-record-85
      *> rules: [1985-SR-VI.5.7.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: level-number-50-in-a-file-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.3 SR2: "Data description entries subordinate to a
      *> CD, FD, or SD entry must have level-numbers with the values 01
      *> through, 49, 66, or 88." The marked entry has the level-number
      *> 50. Fails if only the level-number 77 is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "lv50fdf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-1.
<<             50  F-2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FILE RECORD".
           STOP RUN.
