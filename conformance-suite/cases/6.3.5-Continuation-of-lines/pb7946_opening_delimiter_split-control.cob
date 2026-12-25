      *>--- conformance-case
      *> id: pb7946_opening_delimiter_split-control
      *> rules: [SR-6.3.5-p6, 2002-SR-6.2.4-p7, 2014-SR-6.3.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb7946_opening_delimiter_split:
      *> the delimiter stands on one line. The control marks a line of a
      *> literal continued by the fixed continuation indicator, which
      *> the test uses too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7946SK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB                                                     
<<    -    "CD" TO W.
           DISPLAY W.
           STOP RUN.
