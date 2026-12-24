      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-12
      *> rules: [2002-SR-13.16.42.2-12]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR12 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * §2002:13.16.42.2 SR12: "Data-name-2 may be subordinate to an
      * entry that contains a REDEFINES clause." B1 (data-name-2 of
      * B1R) is subordinate to B REDEFINES A, in working-storage and
      * in a record under an output CD; both are accepted, and B1R
      * shares B1's first positions (GR1), which are A's first two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC X(4) VALUE "12CD".
           05 B REDEFINES A.
              10 B1  PIC XX.
              10 B1R REDEFINES B1 PIC 99.
              10 B2  PIC XX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB1  PIC XX.
              10 CB1R REDEFINES CB1 PIC 99.
              10 CB2  PIC XX.
       PROCEDURE DIVISION.
           ADD 1 TO B1R
           DISPLAY "WS A=" A " B1=" B1 " B2=" B2
           MOVE "41XY" TO CA
           ADD 1 TO CB1R
           DISPLAY "CD CA=" CA " CB1=" CB1 " CB2=" CB2
           STOP RUN.
