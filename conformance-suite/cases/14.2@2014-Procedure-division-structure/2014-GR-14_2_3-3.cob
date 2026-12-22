      *>--- conformance-case
      *> id: 2014-GR-14_2_3-3
      *> rules: [2014-GR-14.2.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.3 GR3 (Procedure division structure). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.2.3-3: OMITTED is accepted for an OPTIONAL
      *> formal by INVOKE, inline invocation and function
       IDENTIFICATION DIVISION.
       CLASS-ID. S44KO.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 R PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           IF A IS OMITTED MOVE "OMT" TO R ELSE MOVE A TO R END-IF.
       END METHOD M.
       END FACTORY.
       END CLASS S44KO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S44FO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 R PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           IF A IS OMITTED MOVE "OMT" TO R ELSE MOVE A TO R END-IF.
       END FUNCTION S44FO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S44KO FUNCTION S44FO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       01 V PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           INVOKE S44KO "M" USING OMITTED RETURNING W
           DISPLAY "IV " W
           INVOKE S44KO "M" USING V RETURNING W
           DISPLAY "IV " W
           DISPLAY "IN " S44KO :: "M" (OMITTED)
           DISPLAY "FN " FUNCTION S44FO (OMITTED)
           STOP RUN.
       END PROGRAM S44OM.
