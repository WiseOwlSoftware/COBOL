      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-27
      *> rules: [2002-GR-A.1.2.3-27]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR27 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR27: data-name-2 has the format 'HHMMSSTT';
      *> its content represents the time the MCS recognizes the message
      *> complete, updated only by the MCS during RECEIVE; what the text
      *> leaves to the implementor, which this test does not show: The
      *> communication facility of Annex A is an optional element an
      *> implementation may omit. The time value itself comes from the
      *> MCS and the clock at RECEIVE. Only the 8-digit HHMMSSTT form of
      *> an I-O CD's MESSAGE TIME item is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTIME.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN           PIC Z9.
       COMMUNICATION SECTION.
       CD COMM-IO FOR I-O
           MESSAGE TIME IS IO-MTIME
           STATUS KEY IS IO-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (IO-MTIME) TO WS-LEN
           DISPLAY "TIME LEN " WS-LEN
           STOP RUN.
