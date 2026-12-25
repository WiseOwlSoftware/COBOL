      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_3-3
      *> rules: [2014-GR-9.3.6-L3.3, GR-9.3.6-L3.3, 2014-GR-9.3.5.2-6,
      *>    GR-9.3.5.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.5, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.3 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MUC
           INTERFACE MUI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 U2 USAGE OBJECT REFERENCE.
       01 K  USAGE OBJECT REFERENCE MUC.
       01 KO USAGE OBJECT REFERENCE MUC ONLY.
       01 IFR USAGE OBJECT REFERENCE MUI.
       01 D  PIC X DYNAMIC LENGTH LIMIT 8.
       01 F  PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "NOMATCH " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           INVOKE MUC "NEW" RETURNING U
           MOVE "a" TO D
           DISPLAY "E DYNAMIC"
           INVOKE U "TD" USING D
           INVOKE U "TD" USING F
           INVOKE U "TF" USING F
           INVOKE U "TF" USING D
           DISPLAY "END"
           STOP RUN.
       END PROGRAM MU.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MUI.
       PROCEDURE DIVISION.
       END INTERFACE MUI.
       IDENTIFICATION DIVISION.
       CLASS-ID. MUC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MUC
           INTERFACE MUI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TD".
       END METHOD TD.
       METHOD-ID. TF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TF".
       END METHOD TF.
       END OBJECT.
       END CLASS MUC.
