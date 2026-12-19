      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p7
      *> rules: [2002-SR-8.4.5-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p7 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 8.4.5 p7:
      *> A cd-name (obsolete element) may be referenced only by
      *> statements and entries in the source element that contains the
      *> communication section in which it is declared; what the text
      *> leaves to the implementor, which this test does not show: The
      *> cd-name exists only in the communication section of Annex A, an
      *> optional facility an implementation may omit. A conforming
      *> compiler may refuse CD, COMMUNICATION SECTION and ACCEPT
      *> MESSAGE COUNT, so no CD use is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-QUEUE PIC X(12) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUE-ALPHA1" TO W-QUEUE
           DISPLAY W-QUEUE
           DISPLAY "NO PORTABLE CD-NAME TEST"
           STOP RUN.
