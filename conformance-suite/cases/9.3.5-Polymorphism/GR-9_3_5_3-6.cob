      *>--- conformance-case
      *> id: GR-9_3_5_3-6
      *> rules: [GR-9.3.5.3-6, 2014-GR-9.3.5.2-6]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:9.3.5.3 GR6 (Polymorphism). An output test: the program
      *> must translate and run and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. §2014:9.3.5.2 GR6
      *> gives the same description, the ALIGNED clause apart: a numeric
      *> argument matches PIC 9(3), an alphanumeric one of the same size
      *> does not. The invocation then fails, with EC-OO-METHOD where
      *> the signature selects the method (§2014:9.3.6), and with
      *> EC-OO-UNIVERSAL where parametric polymorphism, an optional
      *> feature (§2014:9.3.5.2), is not provided: the parameter does
      *> not conform (§2014:14.9.22.3 GR7c). EC-OO takes both. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:9.3.5.3 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-METHOD EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. Shape INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CALC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-SIDE PIC 9(3).
       01 LS-RES PIC 9(6).
       PROCEDURE DIVISION USING LS-SIDE RETURNING LS-RES.
           COMPUTE LS-RES = LS-SIDE * LS-SIDE
           GOBACK.
       END METHOD CALC.
       END OBJECT.
       END CLASS Shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Shape.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 WS-SIDE PIC 9(3) VALUE 5.
       01 WS-TEXT PIC X(3) VALUE "005".
       01 WS-RES PIC 9(6).
       01  WS-RES-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-MATCH SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       NO-MATCH-P.
           DISPLAY "NO MATCH"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           INVOKE Shape "New" RETURNING U
           INVOKE U "CALC" USING WS-SIDE RETURNING WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           INVOKE U "CALC" USING WS-TEXT RETURNING WS-RES
           DISPLAY "MATCHED"
           STOP RUN.
       END PROGRAM MAINPROG.
