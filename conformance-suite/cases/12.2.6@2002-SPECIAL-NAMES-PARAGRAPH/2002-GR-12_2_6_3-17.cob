      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-17
      *> rules: [2002-GR-12.2.6.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR17 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What content of literal-9 must every conforming
      *> 2002 compiler accept as identifying an ISO/IEC 14651:2001
      *> ordering table, and through which observable use of
      *> ordering-name-1 does the table take effect? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE ISO-ORDER IS "ISO14651_2001_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           IF WS-A = WS-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           DISPLAY "ORDER TABLE DECLARED"
           STOP RUN.
