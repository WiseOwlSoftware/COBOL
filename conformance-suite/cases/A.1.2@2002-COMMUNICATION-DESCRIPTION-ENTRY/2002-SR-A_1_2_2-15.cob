      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-15
      *> rules: [2002-SR-A.1.2.2-15]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR15 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR15: data-names 1-6 shall be unique within
      *> the CD entry; any may be replaced by FILLER. GR24: data-name-3
      *> is at positions 15-26, data-name-6 at 32-33; what the text
      *> leaves to the implementor, which this test does not show: The
      *> CD entry belongs to the communication facility of Annex A, an
      *> optional element an implementation may omit. Whether any
      *> program using it compiles is left open. Separately, DISPLAY of
      *> unedited TEXT-LEN gives an implementor-defined device form; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TL-ED PIC Z(3)9.
       COMMUNICATION SECTION.
       CD COMM-IO FOR I-O
           FILLER FILLER TERM-ID TEXT-LEN FILLER STAT-KEY.
       01 IO-REC.
           02 R-HEAD PIC X(14).
           02 R-TERM PIC X(12).
           02 R-TAIL PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKL" TO TERM-ID
           MOVE 42 TO TEXT-LEN
           MOVE "99" TO STAT-KEY
           DISPLAY TERM-ID
           MOVE TEXT-LEN TO TL-ED
           DISPLAY TL-ED
           DISPLAY STAT-KEY
           DISPLAY R-TERM
           DISPLAY R-TAIL (6:2)
           STOP RUN.
