      *>--- conformance-case
      *> id: level-indicator-without-a-space-85
      *> rules: [1985-SR-IV.7.4-p4, 1985-SR-IV.7.4-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: level-indicator-without-a-space-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.4 p4: "the level indicator begins in area A,
      *> followed by at least one space, and then followed with the name
      *> of the subject of entry". In the marked line the level
      *> indicator FD and the file-name F are joined to one word. Fails
      *> if the entry is taken for that of the file F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDJOIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdjoinf.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FDF.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SPACE".
           STOP RUN.
