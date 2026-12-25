      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p3
      *> rules: [2002-GR-14.5.2.1.1-p3, 2014-GR-14.6.2.1.1-p3,
      *>    2014-GR-14.6.3-p7, 2002-GR-14.5.3-p7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p3 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability rule: the test DISPLAYs WS-N, an
      *> unedited numeric PIC 9 item, on lines 53, 55 and 57. 14.9.11.4
      *> GR 1 leaves its device form to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNTR.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC X.
       PROCEDURE DIVISION USING LS-N.
       P1.
           MOVE "1" TO LS-N
           EXIT METHOD.
       P2.
           MOVE "9" TO LS-N.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC X.
       PROCEDURE DIVISION USING LS-N.
       Q1.
           MOVE "2" TO LS-N
           GOBACK.
       Q2.
           MOVE "8" TO LS-N.
       END METHOD M2.
       IDENTIFICATION DIVISION.
       METHOD-ID. M3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC X.
       PROCEDURE DIVISION USING LS-N.
       R1.
           MOVE "3" TO LS-N.
       END METHOD M3.
       END FACTORY.
       END CLASS CNTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE CNTR "M1" USING WS-N
           DISPLAY "M1 N=" WS-N
           INVOKE CNTR "M2" USING WS-N
           DISPLAY "M2 N=" WS-N
           INVOKE CNTR "M3" USING WS-N
           DISPLAY "M3 N=" WS-N
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
