      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-6-2
      *> rules: [2002-GR-13.16.17.3-6, 2014-GR-13.18.18.3-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR6 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:13.16.17.3 GR6: the sending data "is moved to the data item
      *> referenced by each identifier-1 in the order specified, according
      *> to the rules for the MOVE statement". IX is stored first (2), so
      *> OUT-T(IX) then names occurrence 2; in the reverse order the
      *> value would land in occurrence 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX PIC 9 VALUE 1.
       01 OUT-G.
          05 OUT-T PIC 9 OCCURS 3 TIMES.
       01 IN-REC.
          05 IN-N PIC 9 DESTINATION IS IX OUT-T (IX).
       PROCEDURE DIVISION.
           MOVE ZEROS TO OUT-G
           MOVE 2 TO IN-N
           VALIDATE IN-REC
           DISPLAY IX
           DISPLAY OUT-G
           STOP RUN.
