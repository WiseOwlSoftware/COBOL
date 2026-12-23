      *>--- conformance-case
      *> id: SR-8_4_6_3-p1
      *> rules: [SR-8.4.6.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_4_6_3-p1-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3: a program-name is referenced only by CALL, CANCEL,
      *> the program-address-identifier and the end marker.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8).
       PROCEDURE DIVISION.
       M.
<<         MOVE INNERP TO X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       M.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM P3O.
