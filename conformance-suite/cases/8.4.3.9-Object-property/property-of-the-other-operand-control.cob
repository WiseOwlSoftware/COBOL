      *>--- conformance-case
      *> id: property-of-the-other-operand-control
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3, 2002-SR-8.4.2.9.2-4,
      *>    2014-SR-8.4.2.9.2-4, SR-8.4.3.9.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of factory-property-of-an-object-as-sender and
      *> instance-property-of-a-class-as-receiver: FCNT, a property
      *> of the factory object, is used through the class-name, and
      *> IVAL, a property of the instance object, through the object
      *> reference, each as a receiving and as a sending item.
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
           MOVE FCNT OF PFOIC TO W.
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
