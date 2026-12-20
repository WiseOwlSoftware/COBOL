      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-6
      *> rules: [2002-SR-A.1.2.2-6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR6 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR6: data-names shall be unique within the CD
      *> entry; any data-name may be replaced by FILLER. The series maps
      *> IN-QUEUE, IN-LEN and IN-STAT to X(12), 9(4) and XX; what the
      *> text leaves to the implementor, which this test does not show:
      *> The CD entry belongs to the communication facility of Annex A,
      *> an optional element an implementation may omit, so its
      *> acceptance is not required. DISPLAY of the unedited numeric
      *> IN-LEN has an implementor-defined device form; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-LEN PIC ZZZ9.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           IN-QUEUE FILLER FILLER FILLER FILLER FILLER
           FILLER IN-LEN FILLER IN-STAT FILLER.
       PROCEDURE DIVISION.
           MOVE "ORDERS" TO IN-QUEUE
           MOVE 42 TO IN-LEN
           MOVE "00" TO IN-STAT
           DISPLAY "[" IN-QUEUE "]"
           MOVE IN-LEN TO ED-LEN
           DISPLAY "[" ED-LEN "]"
           DISPLAY IN-STAT
           STOP RUN.
