      *>--- conformance-case
      *> id: relation-of-a-numeric-item-with-a-pointer
      *> rules: [2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: relation-of-a-pointer-with-a-numeric-item-control
      *>---
      *> §2002:8.8.4.1.1.2 SR5: "Identifier-3 and identifier-4 shall
      *> reference data items of class pointer or object, and both
      *> shall be of the same category." The first identifier is the
      *> numeric one. Fails if the class of the second operand is asked
      *> only after a pointer in the first place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 NUM PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF NUM = PTR DISPLAY "EQUAL" END-IF
           DISPLAY "DONE"
           STOP RUN.
