      *>--- conformance-case
      *> id: 2002-AR-15_52_2-2
      *> rules: [2002-AR-15.52.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.52.2 2): "The value of argument-2 shall not be
      *> zero." With 5 and with -5 MOD has a value: 11 modulo 5 is 1,
      *> and 11 modulo -5 is 11 - (-5 * INTEGER (11 / -5)) = 11 - (-5
      *> * -3) = -4. With an item that holds zero the argument is in
      *> error and EC-ARGUMENT-FUNCTION is raised (§2002:15.2).
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC S9 VALUE 5.
       01 R PIC S9(3) VALUE 0.
       01 R-E PIC --9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE R = FUNCTION MOD (11, D)
           MOVE R TO R-E
           DISPLAY "FIVE  " R-E
           MOVE -5 TO D
           COMPUTE R = FUNCTION MOD (11, D)
           MOVE R TO R-E
           DISPLAY "MINUS " R-E
           MOVE 0 TO D
           DISPLAY "ZERO"
           COMPUTE R = FUNCTION MOD (11, D)
           STOP RUN.
