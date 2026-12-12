      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6236-skeleton-property-accessors-differ
      *> rules: [SR-8.4.3.9.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 8.4.3.9.3 SR7: "The
      *> data description of the item specified in the RETURNING phrase
      *> of the get property method shall be the same as the data
      *> description of the item specified as the USING parameter of the
      *> set property method."
      *>   cite.py: OK  8.4.3.9.3 7)  (Syntax rules)
      *> The parameterized, unexpanded P6236CS (USING T) writes a GET
      *> PROPERTY BAL RETURNING PIC 9(5) and a SET PROPERTY BAL USING
      *> PIC X(3): two descriptions of one property, whichever class an
      *> expansion names for T.  Refused as in a class with no USING
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236CM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236CM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236CS INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           DISPLAY "SET:" LK-V.
       END METHOD.
       END OBJECT.
       END CLASS P6236CS.
