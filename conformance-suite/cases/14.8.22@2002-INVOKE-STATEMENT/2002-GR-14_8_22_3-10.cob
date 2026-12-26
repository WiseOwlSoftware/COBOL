      *>--- conformance-case
      *> id: 2002-GR-14_8_22_3-10
      *> rules: [2002-GR-14.8.22.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.3 GR10 (INVOKE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> §2002:13.4.2 SR1: within a class definition the working-storage
      *> section may be specified only in a factory or instance
      *> definition, not in a method definition; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last MOVE references P as the receiving item: that is a
      *> reference too, and the declarative runs again. Fails if only a
      *> sending reference is checked.
      *> The first INVOKE statement gives an argument: the condition is
      *> set for a "parameter for which the omitted-argument condition
      *> is true", so both references go through and EXC is not shown.
      *> Fails if every reference to an OPTIONAL parameter sets it.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. OMCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T PIC X(5).
       LINKAGE SECTION.
       01  P PIC X(5).
       PROCEDURE DIVISION USING OPTIONAL P.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       D1-P.
           DISPLAY "EXC"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           IF P IS OMITTED
               DISPLAY "OMITTED"
           END-IF
           MOVE P TO T
           DISPLAY "AFTER"
           IF P IS NOT OMITTED
               DISPLAY "VALUE " T
           END-IF
           MOVE "STORE" TO P
           DISPLAY "AFTER STORE"
           EXIT METHOD.
       END METHOD CHK.
       END FACTORY.
       END CLASS OMCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG PIC X(5) VALUE "GIVEN".
       PROCEDURE DIVISION.
           INVOKE OMCLS "CHK" USING ARG
           DISPLAY "ARGUMENT " ARG
           INVOKE OMCLS "CHK" USING OMITTED
           STOP RUN.
       END PROGRAM MAINP.
