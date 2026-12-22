      *>--- conformance-case
      *> id: SR-7_2_1-p3-malformed
      *> rules: [SR-7.2.1-p3]
      *> files: [RB2.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: REPLACE statements shall be syntactically
      *> correct after the action of COPY REPLACING. RB2 line 1
      *> becomes REPLACE AA BY BB., whose operands are not pseudo-
      *> text (§2023:7.2.4.2), the one violation. Control:
      *> SR-7_2_1-p3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY RB2 REPLACING ==:T:== BY ==REPLACE==.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
