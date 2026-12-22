      *>--- conformance-case
      *> id: 2002-GR-7-p7
      *> rules: [2002-GR-7-p7, 2014-GR-7.1-p7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p7 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CV-NUM AS 42
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-NUM CONSTANT FROM CV-NUM.
       PROCEDURE DIVISION.
           DISPLAY C-NUM
           STOP RUN.
