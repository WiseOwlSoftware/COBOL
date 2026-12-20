      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-15
      *> rules: [2002-GR-A.1.2.3-15]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR15 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR15: output CD information is not sent to
      *> the terminal but is communication between program and MCS; GR16
      *> gives data-name-1 and data-name-2 as 9(4) and data-name-5 as
      *> X(12); what the text leaves to the implementor, which this test
      *> does not show: The CD entry belongs to the communication
      *> facility of Annex A, an optional element an implementation may
      *> omit. GR15 governs only what the MCS sends, so no portable
      *> program can observe it. Separately, the test DISPLAYs unedited
      *> numerics OC-COUNT and OC-LEN; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC X(4).
       01 WS-LEN PIC X(4).
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OC-COUNT
           TEXT LENGTH IS OC-LEN
           STATUS KEY IS OC-STATUS
           ERROR KEY IS OC-ERR
           SYMBOLIC DESTINATION IS OC-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OC-COUNT
           MOVE 5 TO OC-LEN
           MOVE "TERM1" TO OC-DEST
           MOVE OC-COUNT TO WS-COUNT
           MOVE OC-LEN TO WS-LEN
           DISPLAY WS-COUNT
           DISPLAY WS-LEN
           DISPLAY "[" OC-DEST "]"
           STOP RUN.
