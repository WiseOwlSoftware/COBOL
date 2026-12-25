      *>--- conformance-case
      *> id: program-name-of-digits-85
      *> rules: [1985-SR-IV.4.2.2.1.1-p5]
      *> flag: {kind: syntax, at: [85]}
      *> control: program-name-of-digits-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1 p5: "With the exception of section-names,
      *> paragraph-names, segment-numbers, and level-numbers, all
      *> user-defined words must contain at least one alphabetic
      *> character." The program-name of the marked line has digits
      *> alone.
      *> Fails if only the names of the Data Division are held to the
      *> rule.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. 1234.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NAMED".
           STOP RUN.
