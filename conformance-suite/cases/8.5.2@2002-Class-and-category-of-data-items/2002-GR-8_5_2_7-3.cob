      *>--- conformance-case
      *> id: 2002-GR-8_5_2_7-3
      *> rules: [2002-GR-8.5.2.7-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.7 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: 8.5.2.7 GR3: an item
      *> explicitly or implicitly usage national is national, so LENGTH
      *> gives 5 character positions; but the test DISPLAYs WS-LEN, an
      *> unedited numeric item; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IMPL         PIC N(5).
       01  WS-EXPL         PIC N(5) USAGE NATIONAL.
       01  WS-LEN          PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AB" TO WS-IMPL
           MOVE N"CD" TO WS-EXPL
           MOVE FUNCTION LENGTH(WS-IMPL) TO WS-LEN
           DISPLAY "IMPL LEN " WS-LEN
           MOVE FUNCTION LENGTH(WS-EXPL) TO WS-LEN
           DISPLAY "EXPL LEN " WS-LEN
           IF WS-IMPL = N"AB   "
               DISPLAY "IMPL EQUAL"
           ELSE
               DISPLAY "IMPL NOT EQUAL"
           END-IF
           IF WS-EXPL = N"CD   "
               DISPLAY "EXPL EQUAL"
           ELSE
               DISPLAY "EXPL NOT EQUAL"
           END-IF
           STOP RUN.
