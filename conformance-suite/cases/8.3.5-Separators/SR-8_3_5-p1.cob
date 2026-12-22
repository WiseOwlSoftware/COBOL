      *>--- conformance-case
      *> id: SR-8_3_5-p1
      *> rules: [SR-8.3.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.5: no separator is recognised inside a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(9) VALUE ", ; . ( )".
       PROCEDURE DIVISION.
       M.
           DISPLAY A "==a==" ": :" "'q', " 'x "y". z' "*> no".
           DISPLAY "STOP RUN. DISPLAY 'A'.".
           STOP RUN.
