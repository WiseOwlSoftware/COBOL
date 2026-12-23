      *>--- conformance-case
      *> id: SR-14_8_2_2-p3
      *> rules: [SR-14.8.2.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.2 (Parameters). A refusal: the rule forbids line 8
      *> of the program below, and WiseOwl refuses it at 2023 with
      *> COBOL1688 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           CALL "VLES" AS NESTED USING E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 L1 PIC X(2).
          05 LT PIC X OCCURS DYNAMIC FROM 1 TO 9.
       PROCEDURE DIVISION USING LF.
           GOBACK.
       END PROGRAM VLES.
       END PROGRAM VLE.
