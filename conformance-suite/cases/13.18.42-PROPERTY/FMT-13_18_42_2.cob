      *>--- conformance-case
      *> id: FMT-13_18_42_2
      *> rules: [FMT-13.18.42.2, FMT-13.16.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.2 (PROPERTY clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.42.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 42 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PCLS
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PCLS.
       01 W PIC 9(3).
       01  W-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PCLS "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM PMAIN.
