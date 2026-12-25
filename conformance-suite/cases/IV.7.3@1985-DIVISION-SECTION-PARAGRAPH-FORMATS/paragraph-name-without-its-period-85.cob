      *>--- conformance-case
      *> id: paragraph-name-without-its-period-85
      *> rules: [1985-SR-IV.7.3.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: paragraph-name-without-its-period-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.3.3 p1: "A paragraph consists of a paragraph-name
      *> followed by the separator period and by zero, one, or more
      *> sentences". On the marked line the first sentence follows the
      *> paragraph-name P1 without the period.
      *> Fails if a word in area A is a paragraph-name with or without
      *> its period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNNOPER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "M".
<<     P1  DISPLAY "A".
           STOP RUN.
