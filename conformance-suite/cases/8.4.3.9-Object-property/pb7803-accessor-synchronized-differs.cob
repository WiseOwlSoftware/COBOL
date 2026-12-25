      *>--- conformance-case
      *> id: pb7803-accessor-synchronized-differs
      *> rules: [SR-8.4.3.9.3-7, 2002-SR-8.4.2.9.2-7,
      *>    2014-SR-8.4.2.9.2-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7803-accessor-synchronized-differs-control
      *>---
      *> ISO SR7 of the object property (2002 and 2014 8.4.2.9.2,
      *> 2023 8.4.3.9.3): "The data description of the item specified
      *> in the RETURNING phrase of the get property method shall be
      *> the same as the data description of the item specified as the
      *> USING parameter of the set property method."
      *> SYNCHRONIZED is a clause of the data description entry, so
      *> LK-R (with it) and LK-V (without it) do not have the same data
      *> description, though they agree on every other clause. The
      *> control is pb7803_accessor_same_descriptions.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7803C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC 9(3) COMP VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(3) COMP SYNC.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-VAL TO LK-R
           GOBACK.
       END METHOD.
<<     METHOD-ID. SET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(3) COMP.
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB7803C1.
