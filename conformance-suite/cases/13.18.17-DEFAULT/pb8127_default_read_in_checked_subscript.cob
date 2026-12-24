      *>--- conformance-case
      *> id: pb8127_default_read_in_checked_subscript
      *> rules: [GR-13.18.17.4-1, 2002-GR-13.16.16.3-1,
      *>    2014-GR-13.18.17.3-1, GR-14.9.50.4-6, 2002-GR-14.8.46.3-6,
      *>    2014-GR-14.9.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.12, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8127. ISO 13.18.17.4 GR1 (2002 13.16.16.3 GR1,
      *> 2014 13.18.17.3 GR1): where format validation establishes a
      *> default value, "any subsequent reference to that data item
      *> during the execution of the current VALIDATE statement uses
      *> the default value rather than the actual content of the
      *> item". With checking enabled for EC-DATA-INCOMPATIBLE and
      *> EC-BOUND-SUBSCRIPT the subscript of the DESTINATION
      *> identifier reads 3, never the content "x" of N, so no
      *> exception condition is set to exist and the declarative does
      *> not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T2P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1.
           05  O PIC X OCCURS 5 VALUE ".".
       01  REC.
           05  N PIC 9 DEFAULT 3.
           05  A PIC X DESTINATION IS O(N).
       01  RX REDEFINES REC PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE
               EC-BOUND-SUBSCRIPT.
       P1.
           DISPLAY "D " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           >>TURN EC-DATA-INCOMPATIBLE EC-BOUND-SUBSCRIPT CHECKING ON
           MOVE "xa" TO RX
           VALIDATE REC
           DISPLAY "[" O1 "]"
           STOP RUN.
