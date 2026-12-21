      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-23
      *> rules: [2002-GR-A.1.2.3-23]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR23 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR23: input-output CD information is the
      *> communication between the MCS and the program and does not come
      *> from the terminal; only the 33-position record layout is
      *> observable; what the text leaves to the implementor, which this
      *> test does not show: The communication facility is in Annex A,
      *> an optional element an implementation may omit, and with no MCS
      *> nothing of GR23's MCS-versus-terminal split can be shown. Also
      *> DISPLAY CD-TEXT-LEN shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA         PIC X(11).
       01  LEN-ED           PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  COMM-IO FOR I-O.
       01  COMM-REC.
           05  CD-MSG-DATE  PIC 9(6).
           05  CD-MSG-TIME  PIC 9(8).
           05  CD-TERM      PIC X(12).
           05  CD-TEXT-LEN  PIC 9(4).
           05  CD-END-KEY   PIC X.
           05  CD-STATUS    PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERMINAL-001" TO CD-TERM
           MOVE 11 TO CD-TEXT-LEN
           MOVE "HELLO WORLD" TO MSG-AREA
           MOVE CD-TEXT-LEN TO LEN-ED
           DISPLAY CD-TERM
           DISPLAY LEN-ED
           DISPLAY MSG-AREA
           STOP RUN.
