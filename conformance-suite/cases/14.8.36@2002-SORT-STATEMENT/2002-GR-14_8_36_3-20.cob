      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-20
      *> rules: [2002-GR-14.8.36.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR20: "If the KEY phrase is not specified,
      *> the sequence is determined by the KEY phrase in the data
      *> description entry of the table referenced by data-name-2."
      *> TA's OCCURS clause has the ascending key TK. TB's has the
      *> descending key KA, then the ascending key KB, declared in
      *> the entry in the other order, so an order by the elements
      *> themselves is seen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTOCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 TAE OCCURS 4 ASCENDING KEY IS TK.
             10 TV PIC X.
             10 TK PIC 9.
       01 TB.
          05 TBE OCCURS 6 DESCENDING KEY IS KA ASCENDING KEY IS KB.
             10 KB PIC 9.
             10 KA PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A3B1C4D2" TO TA
           SORT TAE
           DISPLAY TA
           MOVE "1A2B3A1B2A3B" TO TB
           SORT TBE
           DISPLAY TB
           STOP RUN.
