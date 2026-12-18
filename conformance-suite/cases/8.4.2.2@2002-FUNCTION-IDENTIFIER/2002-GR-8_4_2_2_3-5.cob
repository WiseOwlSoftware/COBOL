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
      *> from the confirmation pass's redraft (WEAK original) by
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
       01 WS-R PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE TRIPLE (WS-A) TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM FNEVAL.
