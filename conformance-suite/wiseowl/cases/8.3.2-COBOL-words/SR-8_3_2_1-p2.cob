      *>--- conformance-case
      *> id: SR-8_3_2_1-p2
      *> rules: [SR-8.3.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.1 p2: a compilation-variable-name may be spelled like a
      *> system-name, a data-name, a function-name or a paragraph-name of the
      *> same source.
       >>DEFINE SYSIN AS 2
       >>DEFINE RECURSIVE AS 3
       >>DEFINE MAX AS 4
       >>DEFINE MAIN-P AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS KBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RECURSIVE PIC X VALUE "R".
       01 X PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MAX(1 7) TO X
           DISPLAY X
           DISPLAY RECURSIVE
       >>IF SYSIN = 2 AND RECURSIVE = 3 AND MAX = 4 AND MAIN-P = 5
           DISPLAY "ALL DEFINED"
       >>ELSE
           DISPLAY "LOST"
       >>END-IF
           STOP RUN.
