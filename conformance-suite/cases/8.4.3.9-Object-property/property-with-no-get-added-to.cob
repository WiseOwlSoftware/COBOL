      *>--- conformance-case
      *> id: property-with-no-get-added-to
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-with-no-get-added-to-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR3 (§2002:8.4.2.9.2 SR3, §2014:8.4.2.9.2
      *> SR3): "If the object property is used as a sending item, a get
      *> property method shall exist for property-name-1 in the object
      *> referenced by identifier-1".
      *> ADD 1 TO PV OF O adds to the value that the property has
      *> (§2023:14.9.2.4 GR1), so the property is a sending item and a
      *> receiving item. PV has a set property method, which the MOVE
      *> uses, and no get property method. Fails if the operand after
      *> TO is checked as a receiving item only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRADDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRADDC
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRADDC.
       01 W PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRADDC "NEW" RETURNING O
           MOVE 7 TO PV OF O
<<         ADD 1 TO PV OF O
           IF W = 6
               DISPLAY "W IS 6"
           ELSE
               DISPLAY "W IS NOT 6"
           END-IF
           STOP RUN.
       END PROGRAM PRADDM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRADDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PV PIC 9(3) VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PRADDC.
