      *>--- conformance-case
      *> id: 2002-GR-8_5_1-p2
      *> rules: [2002-GR-8.5.1-p2, 2014-GR-8.5.1-p2, GR-8.5.1.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.1 p2 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: "The hexadecimal literal formats specify the bit
      *> patterns to be used at runtime." The test DISPLAYs a boolean
      *> item, and it reads bytes written through a REDEFINES; both
      *> break portability rules; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-BITS    PIC 1(8) VALUE B"00000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE BX"41" TO WS-BITS
           IF WS-BITS = B"01000001"
               DISPLAY "BX41 OK"
           ELSE
               DISPLAY "BX41 BAD"
           END-IF
           MOVE BX"FF" TO WS-BITS
           IF WS-BITS = B"11111111"
               DISPLAY "BXFF OK"
           ELSE
               DISPLAY "BXFF BAD"
           END-IF
           STOP RUN.
