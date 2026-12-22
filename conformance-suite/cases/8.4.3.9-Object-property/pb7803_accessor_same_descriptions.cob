      *>--- conformance-case
      *> id: pb7803_accessor_same_descriptions
      *> rules: [SR-8.4.3.9.3-7, 2002-SR-8.4.2.9.2-7, 2014-SR-8.4.2.9.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO SR7 of the object property (2002 and 2014 8.4.2.9.2,
      *> 2023 8.4.3.9.3): "The data description of the item specified
      *> in the RETURNING phrase of the get property method shall be
      *> the same as the data description of the item specified as the
      *> USING parameter of the set property method."
      *> CODES has LK-R and LK-V both described PIC X(3) SYNC LEFT, and
      *> PAIRS has two groups of the same elementary entries under other
      *> names: the program is accepted. GR2 and GR3 of the clause make
      *> a property reference the set method's USING argument as a
      *> receiver and the get method's result as a sender, so each value
      *> stored is displayed again: "ABC", then "07XY".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7803M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7803C3
           PROPERTY CODES
           PROPERTY PAIRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB7803C3.
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7803C3 "NEW" RETURNING A
           MOVE "ABC" TO CODES OF A
           MOVE CODES OF A TO T
           DISPLAY "CODES=" T "."
           MOVE "07XY" TO PAIRS OF A
           MOVE PAIRS OF A TO T
           DISPLAY "PAIRS=" T "."
           STOP RUN.
       END PROGRAM PB7803M.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7803C3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-CODE PIC X(3).
       01 W-PAIR PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY CODES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X(3) SYNC LEFT.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-CODE TO LK-R
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY CODES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3) SYNCHRONIZED LEFT.
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-CODE
           GOBACK.
       END METHOD.
       METHOD-ID. GET PROPERTY PAIRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R.
          05 R-N PIC 9(2).
          05 R-X PIC X(2).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-PAIR TO LK-R
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY PAIRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V.
          05 V-N PIC 9(2).
          05 V-X PIC X(2).
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-PAIR
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB7803C3.
