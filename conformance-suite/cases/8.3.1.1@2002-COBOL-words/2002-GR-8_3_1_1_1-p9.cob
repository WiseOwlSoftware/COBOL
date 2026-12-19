      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p9
      *> rules: [2002-GR-8.3.1.1.1-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p9 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> p9: for externalized words without AS, the implementor defines
      *> the mapping. GRL2.1: only program-names of outermost programs
      *> are externalized; EXTSUB here is nested; what the text leaves
      *> to the implementor, which this test does not show: p9 'the
      *> implementor defines the mapping between the user-defined word
      *> and the ... externalized name' leaves the external name open.
      *> Portable: GRL5.2a maps CALL literal by 'the same ... mapping
      *> rules'; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTNAME-MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "START".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           CALL "EXTSUB"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM EXTNAME-MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       PROCEDURE DIVISION.
           DISPLAY "IN EXTSUB"
           EXIT PROGRAM.
       END PROGRAM EXTSUB.
