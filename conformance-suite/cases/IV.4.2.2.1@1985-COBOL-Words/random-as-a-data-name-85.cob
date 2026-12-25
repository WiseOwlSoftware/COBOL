      *>--- conformance-case
      *> id: random-as-a-data-name-85
      *> rules: [1985-SR-IV.4.2.2.1-2, 1985-SR-IV.4.2.2.1.4-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: sum-as-a-data-name-85-control
      *>---
      *> §1985:IV.4.2.2.1 SR2: "The COBOL words LENGTH, RANDOM, and SUM
      *> may not be used as a system-name or as a user-defined word
      *> regardless of context." The marked line describes a data item
      *> named RANDOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANNAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 RANDOM PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
