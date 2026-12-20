      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-18
      *> rules: [2002-GR-A.1.2.3-18]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR18 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR18: 'It is the responsibility of the user
      *> to ensure that the value of the data item referenced by
      *> data-name-1 is valid' at SEND, PURGE, ENABLE/DISABLE OUTPUT
      *> time; what the text leaves to the implementor, which this test
      *> does not show: The communication facility is Annex A, an
      *> optional element an implementation may omit. GR18 only puts a
      *> duty on the user. Its effect is seen only through
      *> SEND/PURGE/ENABLE against an MCS, which is environment-defined.
      *> Also DISPLAY OUT-COUNT shows an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT18.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MAX           PIC 9(4) VALUE 2.
       01  WS-EDIT          PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT
           ADD 1 TO OUT-COUNT
           MOVE OUT-COUNT TO WS-EDIT
           DISPLAY WS-EDIT
           IF OUT-COUNT NOT < 1 AND OUT-COUNT NOT > WS-MAX
               DISPLAY "COUNT VALID"
           ELSE
               DISPLAY "COUNT INVALID"
           END-IF
           STOP RUN.
