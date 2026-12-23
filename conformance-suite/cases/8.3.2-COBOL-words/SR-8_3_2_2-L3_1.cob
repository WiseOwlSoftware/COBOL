      *>--- conformance-case
      *> id: SR-8_3_2_2-L3_1
      *> rules: [SR-8.3.2.2-L3.1, GR-8.3.2.2-p8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 SRL3.1 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.3.2.2 SRL3.1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "DBLFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE AS "DBLFN".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4).
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TWICE(X) TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MAINP.
