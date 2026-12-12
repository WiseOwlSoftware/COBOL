      *>--- conformance-case
      *> id: pb6379-inline-argument-undefined-through-formal
      *> rules: [SR-8.4.3.4.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6379 - an inline method invocation's identifier
      *> argument resolves as an INVOKE's does. 8.4.3.4.3 SR3 (cite.py
      *> OK): "One of the INVOKE statements specified in General rule 1
      *> shall be valid according to 14.9.23, INVOKE statement, syntax
      *> rules", and 8.4.2.1 (OK) requires "a reference that uniquely
      *> identifies that resource". The receiver X is described with the
      *> parameter-name T, so the method is the expansion's, but the
      *> argument NO-SUCH-NAME names nothing in any expansion: COBOL1639,
      *> as INVOKE X "M" USING NO-SUCH-NAME draws.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB6379C USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
           SET R TO X :: "M" (NO-SUCH-NAME).
       END METHOD PUT.
       END OBJECT.
       END CLASS PB6379C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6379M.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB6379M.
