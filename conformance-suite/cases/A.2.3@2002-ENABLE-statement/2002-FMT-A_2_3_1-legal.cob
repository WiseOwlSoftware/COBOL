      *>--- conformance-case
      *> id: 2002-FMT-A_2_3_1-legal
      *> rules: [2002-FMT-A.2.3.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.1 (ENABLE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> ENABLE OUTPUT cd-name-1 with an output CD (SR3). The test's
      *> DATA DIVISION puts COMMUNICATION SECTION before
      *> WORKING-STORAGE, but 2002 orders it after WORKING-STORAGE; what
      *> the text leaves to the implementor, which this test does not
      *> show: The ENABLE statement and the COMMUNICATION SECTION belong
      *> to the communication facility of Annex A, which an
      *> implementation may omit. Whether ENABLE is translated at all,
      *> and what it does at run time, is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ENABLE OUTPUT CD-OUT
           END-IF
           DISPLAY "ENABLE OUTPUT ACCEPTED"
           STOP RUN.
