*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb374_ec_mcs_names_raise
*> rules: [GR-14.9.29.4-1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB374, PB4744 - the asynchronous messaging facility's
      *> exception-names are ordinary 2023 level-3 names (Table 13,
      *> ISO 14.6.13.1.6: EC-MCS-INVALID-TAG, EC-MCS-MESSAGE-LENGTH, all
      *> nonfatal). A RAISE raises one like any level-3 name: 14.9.29.4
      *> GR1 "the associated exception condition is raised", with
      *> checking enabled by the TURN directive for the declarative and
      *> by the WHEN phrase for the PERFORM. Both are NONFATAL, so
      *> control continues after the RAISE. (SEND and RECEIVE raise the
      *> same names; their cases are under 14.9.31 and 14.9.38.)
       >>TURN EC-MCS-INVALID-TAG CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB374EC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS-INVALID-TAG.
       D1-P.
           DISPLAY "DECLARATIVE "
               FUNCTION TRIM (FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-MCS-INVALID-TAG.
           DISPLAY "AFTER RAISE".
           PERFORM
               RAISE EXCEPTION EC-MCS-MESSAGE-LENGTH
           WHEN EC-MCS-MESSAGE-LENGTH
               DISPLAY "WHEN "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb6298-raise-fatal-unchecked-below-2002
*> rules: [GR-14.9.29.4-1]
*> portable: unverified
*>---
      *> kb/Work PB6298 (review R1-1) - the below-edition refusal of
      *> pb6298_raise_fatal_unchecked_raises_no_condition: the RAISE
      *> statement (ISO 14.9.29) and exception conditions are ISO/IEC
      *> 1989:2002 introductions, so at COBOL-85 this source does not
      *> describe a program and the compiler refuses the RAISE statement
      *> with COBOL0876.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298R85.
       PROCEDURE DIVISION.
       SUB-P.
           RAISE EXCEPTION EC-BOUND-REF-MOD
           DISPLAY "NEVER COMPILED"
           STOP RUN.
*>--- test
*> id: pb867-raise-checking-below-2002
*> rules: [GR-14.9.29.4-1]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.29-RAISE/pb867_raise_checking_not_enabled
      *> (kb/Work PB867). RAISE (ISO 14.9.29), USE AFTER EXCEPTION
      *> CONDITION (14.9.49) and the >>TURN directive (7.3.25) are all
      *> ISO/IEC 1989:2002 introductions, so at COBOL-85 this source does
      *> not describe a program: the compiler refuses the first construct
      *> the edition does not have with COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB867N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB867N.
       U-P.
           DISPLAY "DECL [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-PB867N
           DISPLAY "AFTER [" FUNCTION EXCEPTION-STATUS "]"
       >>TURN EC-USER-PB867N CHECKING ON
           RAISE EXCEPTION EC-USER-PB867N
           STOP RUN.
       END PROGRAM PB867N.
*>--- test
*> id: pb6298_raise_fatal_unchecked_raises_no_condition
*> rules: [GR-14.9.29.4-1, GR-14.6.13.1.3-8]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6298 (review R1-1) - the RAISE arm of
      *> pb6298_unchecked_abort_raises_no_condition: a RAISE of a FATAL
      *> exception-name whose checking is NOT enabled raises no exception
      *> condition, so an ACTIVATING element that has checking enabled
      *> never sees one.
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the
      *>   execution of a statement or if checking for an exception that
      *>   occurs is not enabled, no exception condition is raised".
      *>   cite.py: OK 14.6.13.1.3 GR8 "If checking for the exception
      *>   condition is not enabled, the implementor defines whether or not
      *>   execution will continue".
      *> MAIN enables EC-BOUND-REF-MOD (its CALL statement activates SUB,
      *> with a USE declarative that would RESUME AT NEXT STATEMENT); SUB
      *> does not, and RAISEs EC-BOUND-REF-MOD (fatal, Table 13). Nothing is
      *> raised in SUB, so nothing reaches MAIN's guard; the
      *> implementor-defined outcome here is to END the run unit
      *> (docs/CONDITIONS_EXCEPTIONS_DESIGN.md, the RAISE runtime row).
      *> Expected: "BEFORE CALL", then the run unit ends. "HANDLED" (the
      *> declarative), "SUB CONTINUED" and "AFTER CALL" are NEVER displayed:
      *> the defect ran MAIN's declarative for the unraised condition and
      *> resumed after the CALL.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298RMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6298RSUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6298RMAIN.

       >>TURN EC-BOUND-REF-MOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298RSUB.
       PROCEDURE DIVISION.
       SUB-P.
           RAISE EXCEPTION EC-BOUND-REF-MOD
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6298RSUB.
*>--- test
*> id: l1c23_raise_identifier_sending
*> rules: [SR-14.9.29.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.29.3 SR3 — RAISE identifier-1 is a SENDING operand
      *> Rule: "Identifier-1 is a sending operand."
      *>   cite.py: OK  §2023:14.9.29.3 SR3  (Syntax rules)
      *> Consequence exercised: identifier-1 may be an object reference that the standard forbids as a
      *> RECEIVING operand, and RAISE only reads it:
      *>   §2023:8.4.3.8.3 SR2 (SELF) "This identifier format shall not be specified as a receiving operand."
      *>     cite.py: OK  §2023:8.4.3.8.3 SR2  (Syntax rules)
      *>   §2023:8.4.3.6.3 SR1 "EXCEPTION-OBJECT shall not be specified as a receiving operand."
      *>     cite.py: OK  §2023:8.4.3.6.3 SR1  (Syntax rules)
      *> Semantics used for the expected lines:
      *>   §2023:14.9.29.4 GR2 "If identifier-1 is specified, EXCEPTION-OBJECT is set to reference the object
      *>   referenced by identifier-1. If there is no applicable declarative, processing continues with
      *>   the statement following the RAISE statement."   cite.py: OK  §2023:14.9.29.4 GR2  (General rules)
      *>   §2023:8.4.3.6.4 GR1 "EXCEPTION-OBJECT references the current exception object."
      *>     cite.py: OK  §2023:8.4.3.6.4 GR1  (General rules)
      *> The object is L1C23Y's factory object (SELF in a factory method), so no instance creation is
      *> needed.  No declarative is declared anywhere, so each RAISE continues with the next statement.
      *> EXPECTED OUTPUT, derived:
      *>   EO-IS-SELF     RAISE SELF (legal only because identifier-1 is sending) sets EXCEPTION-OBJECT
      *>                  to the object SELF references, which O was set to beforehand.
      *>   EO-STILL-SELF  RAISE EXCEPTION-OBJECT (legal only because identifier-1 is sending) sets
      *>                  EXCEPTION-OBJECT to the object EXCEPTION-OBJECT references -- the same object.
      *>   O-INTACT       O, a sending operand of the third RAISE, still references that object.
      *>   BACK           control returns to the invoking program after the method's GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C23Y.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C23Y "RAISER"
           DISPLAY "BACK"
           GOBACK.
       END PROGRAM L1C23M.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C23Y.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. RAISER.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET O TO SELF
           RAISE SELF
           IF EXCEPTION-OBJECT = O
               DISPLAY "EO-IS-SELF"
           ELSE
               DISPLAY "EO-NOT-SELF"
           END-IF
           RAISE EXCEPTION-OBJECT
           IF EXCEPTION-OBJECT = O
               DISPLAY "EO-STILL-SELF"
           ELSE
               DISPLAY "EO-CHANGED"
           END-IF
           RAISE O
           SET O2 TO SELF
           IF O = O2
               DISPLAY "O-INTACT"
           ELSE
               DISPLAY "O-CHANGED"
           END-IF
           GOBACK.
       END METHOD RAISER.
       END FACTORY.
       END CLASS L1C23Y.
*>--- test
*> id: l1c23-raise-in-perform-finally
*> rules: [SR-14.9.29.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.29.3 SR4 — RAISE only in imperative-statement-1 of an exception-checking PERFORM
      *> Rule: "Within an exception-checking PERFORM statement, the RAISE statement shall not be
      *>   specified in any imperative statement other than imperative-statement-1."
      *>   cite.py: OK  §2023:14.9.29.3 SR4  (Syntax rules)
      *> The exception-checking PERFORM (format 3) is new in COBOL 2023, so 2023 is the only edition.
      *> The RAISE sits in the FINALLY phrase's imperative statement -- not imperative-statement-1.
      *> Everything else is valid: EC-SIZE-OVERFLOW is a level-3 exception-name (SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23L.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM
               DISPLAY "IMP-1"
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "HANDLER"
           FINALLY
               RAISE EXCEPTION EC-SIZE-OVERFLOW
           END-PERFORM
           STOP RUN.
*>--- test
*> id: l1c23-raise-in-perform-when-phrase
*> rules: [SR-14.9.29.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.29.3 SR4 — RAISE only in imperative-statement-1 of an exception-checking PERFORM
      *> Rule: "Within an exception-checking PERFORM statement, the RAISE statement shall not be
      *>   specified in any imperative statement other than imperative-statement-1."
      *>   cite.py: OK  §2023:14.9.29.3 SR4  (Syntax rules)
      *> The exception-checking PERFORM (format 3) is new in COBOL 2023, so 2023 is the only edition.
      *> The RAISE sits in the imperative statement of the WHEN phrase -- not imperative-statement-1.
      *> Everything else is valid: EC-SIZE-OVERFLOW is a level-3 exception-name (SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23K.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM
               DISPLAY "IMP-1"
           WHEN EC-SIZE-OVERFLOW
               RAISE EXCEPTION EC-SIZE-OVERFLOW
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb4722-raise-exception-name-position
*> rules: [SR-14.9.29.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.29.3 SR1 - RAISE EXCEPTION names a level-3 exception-name; the refusal (COBOL0711) is
      *> reported at the exception-name word (kb/Work PB4722), not at the RAISE keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EXCEPTION EC-BOGUS.
*>--- test
*> id: pb4722-raise-level2-name-position
*> rules: [SR-14.9.29.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.29.3 SR1 - only a level-3 exception-name may be raised; EC-SIZE is level 2. The refusal
      *> (COBOL0710) is reported at the exception-name word (kb/Work PB4722), not at the RAISE keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EXCEPTION EC-SIZE.
*>--- test
*> id: pb4722-raise-non-object-position
*> rules: [SR-14.9.29.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.29.3 SR2 - RAISE identifier-1 shall be an object reference; the refusal (COBOL0848) is
      *> reported at identifier-1 (kb/Work PB4722), not at the RAISE keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE X.
