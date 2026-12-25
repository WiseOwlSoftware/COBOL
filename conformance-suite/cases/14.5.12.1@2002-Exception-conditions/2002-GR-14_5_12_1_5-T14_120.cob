      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_120
      *> rules: [2002-GR-14.5.12.1.5-T14.120, 2014-DOC-A.4.13-10,
      *>    2014-GR-14.6.12.1.5-T14.131, GR-14.6.13.1.6-T13.156]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 120 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: A level-88 entry with no VALID/INVALID phrase is a
      *> condition-name, not content validation (13.16.61.1 Format 5
      *> 'VALUE ... IS {VALID | INVALID}'), so no content error; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-VALIDATE-CONTENT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-CODE         PIC X.
               88  CODE-OK     VALUE "A" "B" IS VALID.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VAL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       VAL-ERR-PARA.
           DISPLAY "DECLARATIVE ENTERED".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "Z" TO WS-CODE
           VALIDATE WS-REC
           DISPLAY "AFTER VALIDATE"
           DISPLAY "CODE " WS-CODE
           STOP RUN.
