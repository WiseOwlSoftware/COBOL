      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-7
      *> rules: [2002-SR-A.1.2.2-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR7 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR7 'The optional clauses may be written in
      *> any order' governs format 2 (output CD); the test only uses an
      *> input CD (SR3) and DISPLAYs unedited numeric IN-LEN; what the
      *> text leaves to the implementor, which this test does not show:
      *> The communication facility of Annex A is an optional element
      *> that an implementation may omit, so whether any CD entry is
      *> accepted at all is left to the implementor; only that the
      *> reordered output CD keeps its GR16 layout is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-CNT PIC Z(3)9.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           SYMBOLIC DESTINATION IS OUT-DEST
           STATUS KEY IS OUT-STAT
           ERROR KEY IS OUT-ERR
           TEXT LENGTH IS OUT-LEN
           DESTINATION COUNT IS OUT-CNT.
       01 OUT-REC.
          02 FILLER PIC X(8).
          02 R-STAT PIC XX.
          02 R-ERR PIC X.
          02 R-DEST PIC X(12).
       PROCEDURE DIVISION.
           MOVE "AB" TO OUT-STAT
           MOVE "X" TO OUT-ERR
           MOVE "DESTINATION1" TO OUT-DEST
           MOVE 7 TO OUT-CNT
           MOVE OUT-CNT TO ED-CNT
           DISPLAY R-STAT
           DISPLAY R-ERR
           DISPLAY R-DEST
           DISPLAY ED-CNT
           STOP RUN.
