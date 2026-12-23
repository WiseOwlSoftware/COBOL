      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L2_5
      *> rules: [2014-GR-9.3.6-L2.5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL2.5 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r8 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16LT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S16LTA
           CLASS S16LTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE S16LTA.
       01 B USAGE OBJECT REFERENCE S16LTB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S16LTA "NEW" RETURNING A.
           INVOKE S16LTB "NEW" RETURNING B.
           INVOKE A "TN" USING BY CONTENT 123.
           INVOKE A "TX" USING BY CONTENT "ABCDE".
           INVOKE B "TN" USING BY CONTENT 456.
           INVOKE B "TX" USING BY CONTENT "VWXYZ".
           STOP RUN.
       END PROGRAM S16LT.
       IDENTIFICATION DIVISION.
       CLASS-ID. S16LTA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 P PIC 99.
       PROCEDURE DIVISION USING P.
           MOVE P TO E.
           DISPLAY "TN " E.
       END METHOD TN.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC X(3).
       PROCEDURE DIVISION USING Q.
           DISPLAY "TX " Q.
       END METHOD TX.
       END OBJECT.
       END CLASS S16LTA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S16LTB INHERITS FROM S16LTA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S16LTA.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S16LTB.
