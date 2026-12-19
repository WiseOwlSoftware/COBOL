      *>--- conformance-case
      *> id: 2002-GR-8_4_2_2_3-5
      *> rules: [2002-GR-8.4.2.2.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.3 GR5 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> expected 12 follows from GR5 d (TRIPLE activated, R = 4 * 3),
      *> but DISPLAY WS-R shows an unedited numeric item, whose device
      *> form the 2002 text leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(2).
       01 R PIC 9(2).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 3
           GOBACK.
       END FUNCTION TRIPLE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNEVAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRIPLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 4.
       01 WS-R PIC 9(2) VALUE 0.
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE TRIPLE (WS-A) TO WS-R
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM FNEVAL.
