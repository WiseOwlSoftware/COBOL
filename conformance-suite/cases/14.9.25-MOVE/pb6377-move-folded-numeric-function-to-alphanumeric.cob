*>--- conformance-case
*> id: pb6377-move-folded-numeric-function-to-alphanumeric
*> rules: [SR-14.9.25.3-10, GR-15.2-4, 2014-RV-15.6-T22.33,
*>    2014-RV-15.39-T1.1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6377. ISO 15.43.1: "The type of this function depends upon the argument types as follows" - an
      *> Alphanumeric argument (E, numeric-edited, is of class alphanumeric) makes HIGHEST-ALGEBRAIC a NUMERIC
      *> function (cite.py OK). "Numeric functions. These are of the class and category numeric" (15.2 GR4), the
      *> Noninteger row of 14.9.25.3 SR10 Table 16 whatever a particular reference's value (kb/Work PB73), which shall
      *> not move to an alphanumeric receiver. Its value here, 999, is known at compile time and has no decimal point,
      *> but the row is the function's type: the MOVE is refused (COBOL0819) exactly as MOVE FUNCTION SQRT (4) TO X is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6377N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 E PIC ZZ9.
       77 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (E) TO X
           STOP RUN.
