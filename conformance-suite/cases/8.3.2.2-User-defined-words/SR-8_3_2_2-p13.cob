      *>--- conformance-case
      *> id: SR-8_3_2_2-p13
      *> rules: [SR-8.3.2.2-p13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_3_2_2-p13-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p13: the AS phrase takes a literal, not a user-defined
      *> word.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. S1 AS SUBX.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
