      *>--- conformance-case
      *> id: value-condition-name-of-a-strong-group-ok
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
      *>    2002-SR-13.16.61.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-condition-name-of-a-strong-group: the
      *> type declaration has no STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TS TYPEDEF.
           05  G1.
               88  IS-XX VALUE "XX".
               10  F1 PIC X(2).
       01  S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XX" TO F1 OF S.
           IF IS-XX OF S DISPLAY "XX".
           STOP RUN.
