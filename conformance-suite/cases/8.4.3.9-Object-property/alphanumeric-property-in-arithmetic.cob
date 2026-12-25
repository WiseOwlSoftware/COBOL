      *>--- conformance-case
      *> id: alphanumeric-property-in-arithmetic
      *> rules: [2002-SR-8.4.2.9.2-5, 2014-SR-8.4.2.9.2-5,
      *>    SR-8.4.3.9.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphanumeric-property-in-arithmetic-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR5 (§2002:8.4.2.9.2 SR5, §2014:8.4.2.9.2
      *> SR5): "This object property may be specified wherever a data
      *> item with that description would be valid as a sending item."
      *> The get property method of NM returns an item PIC X(3). An
      *> alphanumeric item is no operand of an arithmetic expression
      *> (§2023:8.8.1.1), so the marked line is refused. Fails if a
      *> property passes the check of the operands of an expression
      *> without a look at its description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSNDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRSNDC
           PROPERTY NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRSNDC.
       01 N PIC 9(4) VALUE 0.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRSNDC "NEW" RETURNING O
<<         COMPUTE N = NM OF O + 1
           DISPLAY "W=" W
           STOP RUN.
       END PROGRAM PRSNDM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRSNDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY NM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X(3).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE "123" TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS PRSNDC.
