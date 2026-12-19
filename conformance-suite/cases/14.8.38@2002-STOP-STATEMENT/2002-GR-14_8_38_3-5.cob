      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-5
      *> rules: [2002-GR-14.8.38.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR5 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: literal-1 or the contents of identifier-1 are
      *> passed to the operating system; the program cannot DISPLAY
      *> that, only show that the form is accepted and that the run unit
      *> ends; what the text leaves to the implementor, which this test
      *> does not show: "Any constraints on the value of literal-1 or
      *> the contents of the data item referenced by identifier-1 are
      *> defined by the implementor." Which values are legal, and what
      *> the OS receives, are open. The test also DISPLAYs unedited
      *> numeric WS-CODE (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-156); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE STOP"
           STOP RUN WITH NORMAL STATUS WS-CODE.
       NEXT-PARA.
           DISPLAY "AFTER STOP"
           STOP RUN.
