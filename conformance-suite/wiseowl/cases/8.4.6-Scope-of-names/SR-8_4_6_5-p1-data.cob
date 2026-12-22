      *>--- conformance-case
      *> id: SR-8_4_6_5-p1-data
      *> rules: [SR-8.4.6.5-p1]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.5: a method-name is not a data reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. M5C.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           MOVE GREET TO X.
       END METHOD GREET.
       END FACTORY.
       END CLASS M5C.
