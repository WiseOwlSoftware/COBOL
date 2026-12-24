      *>--- conformance-case
      *> id: 2002-GR-14_5_6-6-2
      *> rules: [2002-GR-14.5.6-6, 2014-GR-13.18.40.4-11,
      *>    2014-GR-14.6.6-6, 2014-GR-8.2-T1.4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR6 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6DRAFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC $9 LOCALE IS US SIZE IS 4.
       01 QC PIC $9 LOCALE SIZE IS 4.
       01 QD PIC $9 LOCALE SIZE IS 4.
       01 D  PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_MONETARY TO GER
           MOVE 7 TO PN
           IF PN = "  $7" DISPLAY "NAMED US" ELSE DISPLAY "NAMED BAD"
           END-IF
           SET LOCALE LC_MONETARY TO US
           MOVE 7 TO QC
           IF QC = "  $7" DISPLAY "CURRENT US"
           ELSE DISPLAY "CURRENT BAD" END-IF
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_MONETARY TO US
           MOVE 7 TO QD
           SET LOCALE LC_MONETARY TO SYSTEM-DEFAULT
           MOVE ZERO TO D
           SET LOCALE LC_MONETARY TO US
           MOVE QD TO D
           DISPLAY "DEEDIT " D
           STOP RUN.
