      *>--- conformance-case
      *> id: 2014-GR-14_6_6-6
      *> rules: [2014-GR-14.6.6-6]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.6 GR6 (Execution). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.6-6: de-editing uses the named locale, or
      *> the one current at the time of de-editing
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEDLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ENG IS "en-US"
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC ZZZZ9.99 LOCALE IS GER SIZE IS 12.
       01 QC PIC ZZZZ9.99 LOCALE SIZE IS 12.
       01 RG REDEFINES QC PIC X(12).
       01 D  PIC 9(5)V99.
       01 D-E PIC ZZZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO ENG
           MOVE 1234.50 TO PN
           MOVE PN TO D
           MOVE D TO D-E
           DISPLAY "NAMED " D-E
           MOVE 1234.50 TO QC
           SET LOCALE LC_MONETARY TO GER
           MOVE "    1.234,50" TO RG
           MOVE QC TO D
           MOVE D TO D-E
           DISPLAY "CURRENT " D-E
           STOP RUN.
