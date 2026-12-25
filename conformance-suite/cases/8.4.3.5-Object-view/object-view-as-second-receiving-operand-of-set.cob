      *>--- conformance-case
      *> id: object-view-as-second-receiving-operand-of-set
      *> rules: [2002-SR-8.4.2.5.2-2, 2014-SR-8.4.2.5.2-2,
      *>    SR-8.4.3.5.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-view-as-second-receiving-operand-of-set-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.3 SR2 (§2002:8.4.2.5.2 SR2, §2014:8.4.2.5.2
      *> SR2): "An object-view shall not be specified as a receiving
      *> operand."
      *> The view stands second in the list of the receiving operands
      *> of SET, after a legal one, and the sending item has the class
      *> of the view, so no other rule is broken. Fails if only the
      *> first receiving operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSETM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVSETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V USAGE OBJECT REFERENCE.
       01 U USAGE OBJECT REFERENCE.
       01 D USAGE OBJECT REFERENCE OVSETC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE OVSETC "NEW" RETURNING D
<<         SET V U AS OVSETC TO D
           IF U = D AND V = D
               DISPLAY "BOTH"
           ELSE
               DISPLAY "NOT BOTH"
           END-IF
           STOP RUN.
       END PROGRAM OVSETM.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVSETC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OVSETC.
