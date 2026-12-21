      *>--- conformance-case
      *> id: FMT-11_5_2
      *> rules: [FMT-11.5.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.5.2 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.5.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       01 RESULT PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RESULT.
           COMPUTE RESULT = ARG-IN * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLE-IT(N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
