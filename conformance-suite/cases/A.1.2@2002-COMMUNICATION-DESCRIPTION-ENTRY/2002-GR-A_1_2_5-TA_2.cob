      *>--- conformance-case
      *> id: 2002-GR-A_1_2_5-TA_2
      *> rules: [2002-GR-A.1.2.5-TA.2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.5 Table A.2 (Communication description entry). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table A.2: error key values are set by the
      *> MCS during SEND, PURGE, ENABLE/DISABLE OUTPUT; 7-9 reserved,
      *> A-Z implementor-defined. The test runs none of these
      *> statements; what the text leaves to the implementor, which this
      *> test does not show: The CD entry and the MCS belong to the
      *> communication facility of Annex A, which an implementation may
      *> omit. 'A-Z Implementor-defined condition' leaves values open.
      *> The program's THRU ranges read the native collating sequence;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERRKEY.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-REC.
          05 OUT-DEST-COUNT PIC 9(4).
          05 OUT-TEXT-LEN   PIC 9(4).
          05 OUT-STATUS     PIC XX.
          05 OUT-ERR        PIC X.
             88 ERR-NONE        VALUE "0".
             88 ERR-UNKNOWN     VALUE "1".
          05 OUT-SYM-DEST   PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "0" TO OUT-ERR
           IF ERR-NONE
               DISPLAY OUT-ERR " NO ERROR"
           END-IF
           MOVE "1" TO OUT-ERR
           IF ERR-UNKNOWN
               DISPLAY OUT-ERR " DESTINATION UNKNOWN"
           END-IF
           STOP RUN.
