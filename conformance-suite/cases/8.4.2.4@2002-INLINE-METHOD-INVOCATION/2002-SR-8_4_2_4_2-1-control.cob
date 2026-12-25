      *>--- conformance-case
      *> id: 2002-SR-8_4_2_4_2-1-control
      *> rules: [2002-SR-8.4.2.4.2-1, 2014-SR-8.4.2.4.2-1,
      *>    SR-8.4.3.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_4_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FREF USAGE OBJECT REFERENCE FACTORY OF C1.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           INVOKE C1 "SELFREF" RETURNING FREF.
           MOVE FREF :: "GETVAL" TO X.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM MAIN1-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SELFREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF C1.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD SELFREF.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9.
       PROCEDURE DIVISION RETURNING V.
           MOVE 7 TO V.
       END METHOD GETVAL.
       END FACTORY.
       END CLASS C1.
