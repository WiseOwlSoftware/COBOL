      *>--- conformance-case
      *> id: 2002-GR-14_5_8-3
      *> rules: [2002-GR-14.5.8-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC1 PIC 9(4)V99 VALUE 1234.56.
       01 WS-ED1  PIC 99.9.
       01 WS-SRC2 PIC 9V9 VALUE 5.5.
       01 WS-ED2  PIC 999.99.
       01 WS-ED3  PIC ZZ9.99.
       PROCEDURE DIVISION.
           MOVE WS-SRC1 TO WS-ED1.
           DISPLAY WS-ED1.
           MOVE WS-SRC2 TO WS-ED2.
           DISPLAY WS-ED2.
           MOVE WS-SRC2 TO WS-ED3.
           DISPLAY WS-ED3.
           STOP RUN.
