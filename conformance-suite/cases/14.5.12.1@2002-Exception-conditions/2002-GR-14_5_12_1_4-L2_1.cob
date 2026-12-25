      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_1
      *> rules: [2002-GR-14.5.12.1.4-L2.1, 2014-GR-14.6.12.1-p1,
      *>    2002-GR-14.5.12.1.4-L2.4, 2014-GR-14.6.12.1.4-L2.4,
      *>    2002-GR-14.5.12.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GRL2.1 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: EXIT METHOD RAISING EXC must name a class whose
      *> declared class is in the header RAISING phrase (14.8.13.2
      *> SR5a); the header has none, so the test is invalid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the raised object reference is described
      *> FACTORY OF MyExc, so the RAISING phrase of the method header
      *> says FACTORY OF MyExc (§2002:14.8.13.2 SR5a: the presence or
      *> absence of the FACTORY phrase is the same); with no applicable
      *> USE for the class and no PROPAGATE, the EXIT is as if
      *> EXCEPTION EC-OO-EXCEPTION were specified (§2002:14.5.12.1.4
      *> rule 4).
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. MyExc INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETF.
       END FACTORY.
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
       LOCAL-STORAGE SECTION.
       01 EXC USAGE OBJECT REFERENCE FACTORY OF MyExc.
       PROCEDURE DIVISION RAISING FACTORY OF MyExc.
           INVOKE MyExc "GETF" RETURNING EXC
           EXIT METHOD RAISING EXC.
       END METHOD THROW.
       END FACTORY.
       END CLASS Thrower.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Thrower.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CATCH-IT SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       CATCH-PARA.
           DISPLAY "CAUGHT EC-OO-EXCEPTION"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE INVOKE"
           INVOKE Thrower "THROW"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM MAINPROG.
