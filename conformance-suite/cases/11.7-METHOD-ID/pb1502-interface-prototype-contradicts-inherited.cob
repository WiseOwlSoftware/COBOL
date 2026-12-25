*>--- conformance-case
*> id: pb1502-interface-prototype-contradicts-inherited
*> rules: [SR-11.7.3-9]
*> source-format: free
*> portable: unverified
*>---
      *> N5OC inherits SPEAK USING X from N5OA and declares a SPEAK with no parameter.  Its method resolution
      *> signature is another one, so 11.7.3 SR4 b) forbids nothing from COBOL 2014 on.  SR9 does: a method-name
      *> "inherited or implemented by the containing definition" has parameters that "obey the rules of conformance
      *> according to 9.3.8.2.3", whose rule 1 asks the same number of them, and "The inheriting interface shall
      *> always conform to each of the inherited interfaces" (9.3.10).  COBOL0829.  SR9 names the factory and the
      *> instance definition where it says what conforms, so another compiler may read it of classes alone.
      *> kb/Work PB1502, PB9782.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N3.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N3.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5OA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE N5OA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5OC INHERITS FROM N5OA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5OA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5OC.
