      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_51
      *> rules: [2002-GR-14.5.12.1.5-T14.51]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 51 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Table 14 row 51: EC-OO-UNIVERSAL Fatal, 'A runtime
      *> type check failed'. The test's SET of a universal sender into a
      *> class-typed receiver is refused by SET SR12; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The TURN precedes the classes (kb/Work PB7261): GR7c sets
      *> EC-OO-UNIVERSAL only if checking is enabled in both the
      *> invoked method and the activator (§2002:14.8.22.3 GR7c), and
      *> a TURN enables what follows it (§2002:7.2.19.3 GR4).
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. BCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS BCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS BCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE BCLS.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD TAKE.
       END OBJECT.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOOUNI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 V-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-UNI SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
           DISPLAY "EC-OO-UNIVERSAL RAISED".
       END DECLARATIVES.
       MAIN-LINE SECTION.
           INVOKE ACLS "NEW" RETURNING U-REF
           INVOKE ACLS "NEW" RETURNING V-REF
           INVOKE U-REF "TAKE" USING V-REF
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM ECOOUNI.
