      *>--- conformance-case
      *> id: pb5580-inherited-prototypes-conflict
      *> rules: [2002-SR-11.2.2-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb5580-inherited-prototypes-conflict-control
      *> source-format: fixed
      *>---
      *> kb/Work PB5580 - 2002 11.2.2 SR7: "If a given method-name is
      *> inherited from more than one inherited class, then, if the
      *> prototypes for these methods are such that to define a method
      *> with the same interface as any one of them in this class would
      *> prevent this class from conforming to all the inherited
      *> classes, then a method with the same method-name shall be
      *> declared in this class." M1 RETURNING PIC X(4) (P58PA) and
      *> M1 RETURNING PIC 9(4) (P58PB): neither conforms to the other,
      *> and P58PC declares no M1, so the class is refused (COBOL2791).
       IDENTIFICATION DIVISION.
       CLASS-ID. P58PA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AAAA" TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58PB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PB.

       IDENTIFICATION DIVISION.
<<     CLASS-ID. P58PC INHERITS FROM P58PA P58PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58PA
           CLASS P58PB.
       END CLASS P58PC.
