      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-17
      *> rules: [2002-GR-13.16.58.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR17 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR18: If program-prototype-name-1 is specified, the TYPEDEF
      *> clause shall be specified for the subject of the entry. PP is
      *> an 01 without TYPEDEF; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTO IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT TYPEDEF USAGE PROGRAM-POINTER TO PROTO.
       01 PP TYPE PPT.
       PROCEDURE DIVISION.
           SET PP TO NULL
           IF PP = NULL
               DISPLAY "NULL OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINP.
