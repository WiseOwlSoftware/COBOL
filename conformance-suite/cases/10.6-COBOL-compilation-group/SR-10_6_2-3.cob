      *>--- conformance-case
      *> id: SR-10_6_2-3
      *> rules: [SR-10.6.2-3, 2014-SR-10.6.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:10.6.2 SR3 (COBOL compilation group). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:10.6.2 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC 9(4).
       01 RES PIC 9(5).
       PROCEDURE DIVISION USING ARG RETURNING RES.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(5).
       01  WS-R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLE-IT(WS-N) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE 1234 TO WS-N
           MOVE FUNCTION DOUBLE-IT(WS-N) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC 9(4).
       01 RES PIC 9(5).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           COMPUTE RES = ARG * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
