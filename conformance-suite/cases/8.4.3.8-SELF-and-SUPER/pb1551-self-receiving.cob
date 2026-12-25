*>--- conformance-case
*> id: pb1551-self-receiving
*> rules: [SR-8.4.3.8.3-2, 2002-SR-8.4.2.8.2-2,
*>    2014-SR-8.4.2.8.2-2, 2002-SR-14.8.35.2-8, 2014-SR-14.9.35.2-8, SR-14.9.39.3-8]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1551-self-receiving-control
*>---
      *> kb/Work PB1551 - ISO 8.4.3.8.3 SR2: "This identifier format shall not
      *> be specified as a receiving operand." (cite.py: OK 8.4.3.8.3 2))
      *> SELF as the RECEIVING operand of SET. The first SET is the legal
      *> direction (SELF the sender); the second writes SELF as the receiver,
      *> which only SR2 forbids. Every receiving position parses SELF so the
      *> receiving chokepoint names SR2 (COBOL3978) - it used to be a parse
      *> error re-coded to 8.9 (COBOL0901, a reserved word misused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551SM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551SM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551SC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           SET O TO SELF
           SET SELF TO O.  *> <<
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551SC.
