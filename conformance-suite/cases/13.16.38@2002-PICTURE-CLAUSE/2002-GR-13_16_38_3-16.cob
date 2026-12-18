      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-16
      *> rules: [2002-GR-13.16.38.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR16 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC   PIC +Z(4)9.99 LOCALE SIZE 20.
       01 WS-PLAIN PIC +Z(4)9.99.
       01 WS-LEN   PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(WS-LOC) TO WS-LEN
           DISPLAY WS-LEN
           MOVE FUNCTION LENGTH(WS-PLAIN) TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
