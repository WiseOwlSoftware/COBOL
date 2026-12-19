      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-3
      *> rules: [2002-GR-8.4.2.5.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.5.3 GR3 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.4.2.5.1 format is: identifier-1 AS [FACTORY OF] class-name-1
      *> [ONLY]. The test writes REF AS C FACTORY, which is not that
      *> format; it also DISPLAYs the unedited numeric N; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD GETSELF.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC X.
       PROCEDURE DIVISION RETURNING V.
           MOVE "1" TO V
           GOBACK.
       END METHOD GETV.
       END FACTORY.
       END CLASS C.
       IDENTIFICATION DIVISION.
       CLASS-ID. D INHERITS C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC X.
       PROCEDURE DIVISION RETURNING V.
           MOVE "2" TO V
           GOBACK.
       END METHOD GETV.
       END FACTORY.
       END CLASS D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           CLASS D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REF USAGE OBJECT REFERENCE.
       01 N PIC X.
       PROCEDURE DIVISION.
           INVOKE C "GETSELF" RETURNING REF
           INVOKE REF AS FACTORY OF C "GETV" RETURNING N
           DISPLAY "C " N
           INVOKE D "GETSELF" RETURNING REF
           INVOKE REF AS FACTORY OF C "GETV" RETURNING N
           DISPLAY "D " N
           STOP RUN.
       END PROGRAM MAINP.
