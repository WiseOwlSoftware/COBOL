      *>--- conformance-case
      *> id: GR-8_4_3_5_4-1
      *> rules: [GR-8.4.3.5.4-1, 2014-GR-8.4.2.5.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR1 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.5.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-V PIC 99.
       PROCEDURE DIVISION RETURNING LS-V.
           MOVE 42 TO LS-V
           GOBACK.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVIEW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-U USAGE OBJECT REFERENCE.
       01 W-C USAGE OBJECT REFERENCE COUNTER.
       01 W-N PIC 99 VALUE 0.
       01  W-N-E PIC Z9.
       PROCEDURE DIVISION.
           INVOKE COUNTER "New" RETURNING W-U
           SET W-C TO W-U AS COUNTER
           INVOKE W-C "GETVAL" RETURNING W-N
           MOVE W-N TO W-N-E
           DISPLAY W-N-E
           STOP RUN.
       END PROGRAM OVIEW.
