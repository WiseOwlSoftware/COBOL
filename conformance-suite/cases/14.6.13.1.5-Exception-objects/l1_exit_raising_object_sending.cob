      *>--- conformance-case
      *> id: l1_exit_raising_object_sending
      *> rules: [GR-14.6.13.1.5-1, SR-14.9.14.3-4,
      *>    2014-GR-14.2.3-12, 2014-GR-14.6.12.1.4-1,
      *>    2014-SR-14.9.13.2-4, 2002-GR-14.5.12.1.4-1,
      *>    GR-14.6.13.1.5-2, 2014-GR-14.6.12.1.4-2,
      *>    2002-GR-14.5.12.1.4-2, 2002-GR-14.1.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.14.3 SR4 — "Identifier-1 is a sending operand."
      *> The EXIT PROGRAM RAISING statement READS the object reference
      *> named by identifier-1; the operand is never a receiving item
      *> of the statement. §2023:14.6.13.1.5 item 1 states that property as
      *> an effect and is the clause this golden derives from: "The
      *> predefined object reference EXCEPTION-OBJECT is set to the
      *> CONTENT of the object reference specified in the RAISE
      *> statement or the RAISING phrase of the EXIT or GOBACK
      *> statement that caused the exception object to be raised."
      *> So the object that W-E of L1SUB03 references is exactly what
      *> EXCEPTION-OBJECT holds in the activator: the value travels OUT
      *> of identifier-1, which is what "sending operand" means. Had
      *> the statement written to the operand instead, no object could
      *> arrive and OBJECT-SENT could not print.
      *> Expected ORDER, from §2023:14.6.13.1.5's EXIT/GOBACK list: item 1
      *> does not apply (W-E's class CL1ERR IS named in L1SUB03's
      *> procedure division header RAISING phrase, satisfying §2023:14.9.14.3
      *> SR5 a), so no EC-OO-EXCEPTION substitution); item 2 applies —
      *> "if a USE statement in the activating runtime element specifies
      *> an applicable class or interface, the associated declarative is
      *> executed. If execution of the declarative completes normally,
      *> execution continues as specified in the activating statement
      *> for normal execution."  Hence SUB-RAISING (before the EXIT),
      *> then the declarative, then AFTER-CALL.
      *> L1EXT03 passes the object of W-M to L1SUB03, which raises it,
      *> and the declarative compares EXCEPTION-OBJECT with W-M:
      *> THE SAME OBJECT.
      *> §2023:14.6.13.1.5 item 2: "The last exception status is set to
      *> indicate that an exception object has been raised." The first
      *> line of the declarative shows it. It is spaces if RAISE alone
      *> sets the status, not the RAISING phrase of EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1EXT03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CL1ERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 W-M USAGE OBJECT REFERENCE CL1ERR.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EXCEPTION OBJECT CL1ERR.
       ERR-P.
           DISPLAY "[" FUNCTION EXCEPTION-STATUS "]".
           DISPLAY "HANDLED".
           SET U TO EXCEPTION-OBJECT.
           IF U NOT = NULL DISPLAY "OBJECT-SENT" END-IF.
           IF EXCEPTION-OBJECT = W-M
               DISPLAY "THE SAME OBJECT"
           ELSE
               DISPLAY "ANOTHER OBJECT"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CL1ERR "NEW" RETURNING W-M.
           CALL "L1SUB03" USING BY CONTENT W-M.
           DISPLAY "AFTER-CALL".
           STOP RUN.
       END PROGRAM L1EXT03.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SUB03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CL1ERR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 W-E USAGE OBJECT REFERENCE CL1ERR.
       PROCEDURE DIVISION USING W-E RAISING CL1ERR.
       SUB-P.
           DISPLAY "SUB-RAISING".
           EXIT PROGRAM RAISING W-E.
       END PROGRAM L1SUB03.

       IDENTIFICATION DIVISION.
       CLASS-ID. CL1ERR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CL1ERR.
