      *>--- conformance-case
      *> id: 2002-SR-8_4_5_5-p1-legal
      *> rules: [2002-SR-8.4.5.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.5 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Function-prototype-names referenced within a source element
      *> shall be ... a function-prototype-name declared in the
      *> REPOSITORY paragraph; DISPLAY WS-R shows an unedited numeric
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * DOUBLER: user-defined function returning twice its argument
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       END FUNCTION DOUBLER.
      * MAINPROG: DOUBLER declared in the REPOSITORY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01 WS-E PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (WS-N) TO WS-R
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM MAINPROG.
