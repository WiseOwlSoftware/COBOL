      *>--- conformance-case
      *> id: pb575-cond-names-of-national-and-bit-groups-control
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5, SR-13.18.63.3-10, SR-13.18.63.3-24,
      *>    2014-SR-13.18.63.2-6, 2002-SR-13.16.61.2-6,
      *>    SR-13.18.63.3-29, 2014-SR-13.18.63.2-24,
      *>    2002-SR-13.16.61.2-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb575-cond-name-national-group-alnum-value,
      *> pb575-cond-name-bit-group-alnum-value and
      *> pb728-cond-name-bit-group-through: the literals are of the
      *> category of each group, and the values of the bit group are a
      *> list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52GRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          88 N-AB VALUE N"AB".
          05 E2 PIC N(2).
       01 GB GROUP-USAGE BIT.
          88 GB-101 VALUE B"101".
          88 GB-ENDS VALUES B"000" B"111".
          05 GB-A PIC 1(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"AB" TO E2
           IF N-AB DISPLAY "N-AB" END-IF
           MOVE B"101" TO GB-A
           IF GB-101 AND NOT GB-ENDS DISPLAY "GB-101" END-IF
           MOVE B"111" TO GB-A
           IF GB-ENDS AND NOT GB-101 DISPLAY "GB-ENDS" END-IF
           STOP RUN.
