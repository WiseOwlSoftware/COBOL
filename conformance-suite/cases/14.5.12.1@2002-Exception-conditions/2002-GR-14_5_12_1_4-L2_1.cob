      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_1
      *> rules: [2002-GR-14.5.12.1.4-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GRL2.1 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MyExc INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS MyExc.

       IDENTIFICATION DIVISION.
       CLASS-ID. Thrower INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MyExc.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. THROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXC USAGE OBJECT REFERENCE MyExc.
       PROCEDURE DIVISION RAISING MyExc.
           INVOKE MyExc "New" RETURNING EXC
           EXIT METHOD RAISING EXC.
       END METHOD THROW.
       END FACTORY.
       END CLASS Thrower.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Thrower
           CLASS MyExc.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CATCH-IT SECTION.
           USE AFTER EXCEPTION OBJECT MyExc.
       CATCH-PARA.
           DISPLAY "CAUGHT MYEXC"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE INVOKE"
           INVOKE Thrower "THROW"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM MAINPROG.
