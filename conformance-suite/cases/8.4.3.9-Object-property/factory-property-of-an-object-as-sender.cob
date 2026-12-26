      *>--- conformance-case
      *> id: factory-property-of-an-object-as-sender
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-of-the-other-operand-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR3 (§2014:8.4.2.9.2, §2002:8.4.2.9.2): for
      *> a property used as a sending item, a get property method
      *> shall exist "in the object referenced by identifier-1 or in
      *> the factory object" of the class that is named after OF.
      *> FCNT is a property of the factory object alone, and the
      *> marked statement takes it from the object that O references.
      *> Fails if the method is sought in the factory object and the
      *> instance object together, whichever stands after OF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFOIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PFOIC
           PROPERTY FCNT
           PROPERTY IVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PFOIC.
       01 W PIC X.
       PROCEDURE DIVISION.
       P1.
           INVOKE PFOIC "NEW" RETURNING O.
           MOVE 5 TO FCNT OF PFOIC.
           MOVE 7 TO IVAL OF O.
<<         MOVE FCNT OF O TO W.
           DISPLAY W.
           MOVE IVAL OF O TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PFOIM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PFOIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FCNT PIC 9 VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IVAL PIC 9 VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PFOIC.
