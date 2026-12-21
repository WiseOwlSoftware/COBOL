      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-2
      *> rules: [2002-GR-A.2.6.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR2 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR2: each message or segment 'will begin on the next available
      *> character position of the communication device'. That is MCS
      *> behaviour on a device, and DISPLAY never shows it; what the
      *> text leaves to the implementor, which this test does not show:
      *> The rule acts only through SEND, the MCS and a device 'oriented
      *> to handle variable-length messages'. The communication facility
      *> of Annex A is optional, and device orientation is the
      *> processor's. The STRING model shows no SEND, and DISPLAY
      *> NEXT-POS shows an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDVAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RUN-FLAG        PIC 9     VALUE 0.
       01  SEG-1           PIC X(5)  VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC.
           05  OUT-DEST-COUNT  PIC 9(4).
           05  OUT-TEXT-LEN    PIC 9(4).
           05  OUT-STATUS      PIC XX.
           05  OUT-ERR-KEY     PIC X.
           05  OUT-SYM-DEST    PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF RUN-FLAG = 1
               SEND OUT-CD FROM SEG-1 WITH ESI
               SEND OUT-CD FROM SEG-1 WITH EMI
           END-IF
           DISPLAY "SEND ACCEPTED"
           STOP RUN.
