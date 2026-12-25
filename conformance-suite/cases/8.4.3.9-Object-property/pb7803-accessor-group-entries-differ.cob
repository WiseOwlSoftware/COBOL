      *>--- conformance-case
      *> id: pb7803-accessor-group-entries-differ
      *> rules: [SR-8.4.3.9.3-7, 2002-SR-8.4.2.9.2-7, 2014-SR-8.4.2.9.2-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7803-accessor-group-entries-differ-control
      *>---
      *> ISO SR7 of the object property (2002 and 2014 8.4.2.9.2,
      *> 2023 8.4.3.9.3): "The data description of the item specified
      *> in the RETURNING phrase of the get property method shall be
      *> the same as the data description of the item specified as the
      *> USING parameter of the set property method."
      *> Two groups of four character positions, whose data descriptions
      *> are the entries subordinate to them: a numeric item before an
      *> alphanumeric one in LK-R, the reverse in LK-V. Fails if
      *> only the entries at level 1, or the lengths, are compared.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7803C2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC X(4) VALUE "07XY".
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R.
          05 R-N PIC 9(2).
          05 R-X PIC X(2).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-VAL TO LK-R
           GOBACK.
       END METHOD.
<<     METHOD-ID. SET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V.
          05 V-X PIC X(2).
          05 V-N PIC 9(2).
       PROCEDURE DIVISION USING LK-V.
           MOVE LK-V TO W-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB7803C2.
