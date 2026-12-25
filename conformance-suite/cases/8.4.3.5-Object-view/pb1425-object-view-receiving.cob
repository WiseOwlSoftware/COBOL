      *>--- conformance-case
      *> id: pb1425-object-view-receiving
      *> rules: [2002-SR-8.4.2.5.2-2, 2014-SR-8.4.2.5.2-2,
      *>    SR-8.4.3.5.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1425-object-view-receiving-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.3 SR2 (§2002:8.4.2.5.2 SR2, §2014:8.4.2.5.2
      *> SR2): "An object-view shall not be specified as a receiving
      *> operand."
      *> §2023:14.9.23.4 GR8: "the result of the activated method is
      *> placed into identifier-4", so the item of the RETURNING phrase
      *> of INVOKE is a receiving operand. U is an item of the
      *> working-storage section and the view of it has the class of
      *> the object that NEW returns, so no other rule is broken. Fails
      *> if only INITIALIZE and SET are checked and the view is ignored
      *> here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425W2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INVOKE PB1425W2C "NEW" RETURNING U AS PB1425W2C
           IF U = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJECT"
           END-IF
           STOP RUN.
       END PROGRAM PB1425W2.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425W2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1425W2C.
