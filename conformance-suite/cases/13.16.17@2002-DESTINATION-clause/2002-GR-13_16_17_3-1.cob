      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-1
      *> rules: [2002-GR-13.16.17.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR1 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.9.11.4 GR1 leaves the device form of a numeric item to the
      *> implementor; WS-OUT PIC 9(3) is DISPLAYed unedited at lines 12,
      *> 14, 16 and 18; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OUT          PIC X(3) VALUE "000".
       01  WS-IN.
           05  IN-NUM      PIC 9(3) DESTINATION IS WS-OUT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "123" TO WS-IN
           MOVE IN-NUM TO IN-NUM
           DISPLAY WS-OUT
           VALIDATE WS-IN
           DISPLAY WS-OUT
           MOVE "456" TO WS-IN
           DISPLAY WS-OUT
           VALIDATE WS-IN
           DISPLAY WS-OUT
           STOP RUN.
