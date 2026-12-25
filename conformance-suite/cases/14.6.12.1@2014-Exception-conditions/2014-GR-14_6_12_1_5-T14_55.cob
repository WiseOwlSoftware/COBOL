      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_55
      *> rules: [2014-GR-14.6.12.1.5-T14.55, 2014-GR-14.9.22.3-10,
      *>    GR-14.9.23.4-10, GR-14.6.13.1.6-T13.80]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 55 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. OMC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-ARG-OMITTED.
       H-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           DISPLAY "START".
           DISPLAY P.
           DISPLAY "AFTER".
           GOBACK.
       END METHOD CHK.
       END FACTORY.
       END CLASS OMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMC.
       PROCEDURE DIVISION.
           INVOKE OMC "CHK" USING OMITTED
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM MAINP.
