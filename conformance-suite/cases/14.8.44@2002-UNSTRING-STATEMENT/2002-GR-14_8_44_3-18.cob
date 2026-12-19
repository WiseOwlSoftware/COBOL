      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-18
      *> rules: [2002-GR-14.8.44.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR18 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR18: operands that occupy the same storage make
      *> the result undefined; only the permitted, non-overlapping form
      *> is portable to show. DISPLAY WS-TAL shows an unedited numeric
      *> item; what the text leaves to the implementor, which this test
      *> does not show: "the result of the execution of this statement
      *> is undefined, even if they are defined by the same data
      *> description entry" leaves open what any overlapping UNSTRING
      *> produces, so only non-overlapping operands can be shown
      *> (undefined: §2002:B.2 item 65); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC   PIC X(11) VALUE "ABC,DE,FGHI".
       01  WS-TAB.
           05  WS-E PIC X(5) OCCURS 3 TIMES.
       01  WS-TAL   PIC 99 VALUE 0.
       01  WS-TAL-ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-E (1) WS-E (2) WS-E (3)
               TALLYING IN WS-TAL
           END-UNSTRING
           MOVE WS-TAL TO WS-TAL-ED
           DISPLAY "[" WS-E (1) "]"
           DISPLAY "[" WS-E (2) "]"
           DISPLAY "[" WS-E (3) "]"
           DISPLAY "[" WS-TAL-ED "]"
           STOP RUN.
