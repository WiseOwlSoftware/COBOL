      *>--- conformance-case
      *> id: 2002-GR-A_2_2-p1
      *> rules: [2002-GR-A.2.2-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A.2.2: DISABLE notifies the MCS to inhibit data
      *> transfer. The test never executes DISABLE or declares a CD, and
      *> it DISPLAYs the unedited numeric WS-TRANSFERS; what the text
      *> leaves to the implementor, which this test does not show:
      *> DISABLE belongs to the communication facility of Annex A, an
      *> optional element an implementation may omit. Whether and how
      *> the MCS inhibits transfer is left to the implementation, so
      *> only acceptance of the form is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISABTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RUN-FLAG        PIC X VALUE 'N'.
       COMMUNICATION SECTION.
       CD  COMM-OUT FOR OUTPUT
           DESTINATION COUNT IS CO-DEST-COUNT
           TEXT LENGTH IS CO-TEXT-LEN
           STATUS KEY IS CO-STATUS
           ERROR KEY IS CO-ERR
           SYMBOLIC DESTINATION IS CO-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-RUN-FLAG = 'Y'
               DISABLE OUTPUT COMM-OUT
           END-IF
           DISPLAY 'DISABLE ACCEPTED'
           STOP RUN.
