      *>--- conformance-case
      *> id: GR-9_3_12-p1
      *> rules: [GR-9.3.12-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.12 (Objects). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-07 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISHOW.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       END METHOD SHOW.
       END INTERFACE ISHOW.
       IDENTIFICATION DIVISION.
       CLASS-ID. ITEMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE ISHOW.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS ISHOW.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "ITEM SHOWN".
       END METHOD SHOW.
       END OBJECT.
       END CLASS ITEMC.
       IDENTIFICATION DIVISION.
       CLASS-ID. BOX INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE T.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
           INVOKE X "SHOW".
       END METHOD RUNIT.
       END FACTORY.
       END CLASS BOX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ITEMC
           CLASS BOX
           INTERFACE ISHOW
           CLASS SBOX EXPANDS BOX USING ISHOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE ISHOW.
       01 I USAGE OBJECT REFERENCE ITEMC.
       PROCEDURE DIVISION.
           INVOKE ITEMC "NEW" RETURNING I.
           SET R TO I.
           INVOKE SBOX "RUNIT" USING R.
           STOP RUN.
       END PROGRAM MAINP.
