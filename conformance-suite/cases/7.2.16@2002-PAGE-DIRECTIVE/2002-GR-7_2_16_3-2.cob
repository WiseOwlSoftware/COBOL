      *>--- conformance-case
      *> id: 2002-GR-7_2_16_3-2
      *> rules: [2002-GR-7.2.16.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.16.3 GR2 (PAGE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGEDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       >>PAGE
       01 Y PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE PAGE"
       >>PAGE
           ADD 1 TO X
           DISPLAY "AFTER PAGE " X Y
           STOP RUN.
