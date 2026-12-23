      *>--- conformance-case
      *> id: pb8171_boolean_of_integer_zero
      *> rules: [AR-15.13.3-1, AR-15.13.3-2, RV-15.13.4-1,
      *>     2002-AR-15.11.2-1, 2002-AR-15.11.2-2, 2014-FMT-15.12.1,
      *>    2014-AR-15.12.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8171 - WiseOwl COBOL's reading of BOOLEAN-OF-INTEGER
      *> argument-1 (docs/conformance D-BOOLEAN-OF-INTEGER-ZERO).
      *> "Argument-1 shall be a positive integer" and "Argument-2
      *> shall be a positive nonzero integer" stand side by side
      *> (§2002:15.11.2 AR1 and AR2, §2014:15.12.2 AR1 and AR2,
      *> §2023:15.13.3 AR1 and AR2): only the second excludes zero, so
      *> argument-1 may be zero and returns argument-2 zero positions
      *> (§2002:15.11.3 RV1, §2014:15.12.3 RV1, §2023:15.13.4 RV1).
      *> The text also bears the reading that refuses zero, so this
      *> is a test of WiseOwl COBOL and no test of the standard.
      *> With EC-ARGUMENT-FUNCTION checking on:
      *>   ZERO ITEM, ZERO EXPRESSION  no RAISED, 0000
      *>   ROUND TRIP  INTEGER-OF-BOOLEAN(B"0000") is 0, and
      *>               BOOLEAN-OF-INTEGER of it is 0000 again
      *>   ONE         0001, a control
      *>   MINUS ONE   RAISED (AR1 under either reading)
      *>   LENGTH ZERO RAISED (AR2)
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8171A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z      PIC S9(4) VALUE 0.
       01  L      PIC 9 VALUE 0.
       01  B0     PIC 1(4) VALUE B"0000".
       01  B      PIC 1(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "ZERO ITEM".
           MOVE B"1111" TO B.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(Z 4) TO B.
           DISPLAY "  " B.
           DISPLAY "ZERO EXPRESSION".
           MOVE B"1111" TO B.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(Z * 2 4) TO B.
           DISPLAY "  " B.
           DISPLAY "ROUND TRIP".
           MOVE B"1111" TO B.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(
               FUNCTION INTEGER-OF-BOOLEAN(B0) 4) TO B.
           DISPLAY "  " B.
           DISPLAY "ONE".
           MOVE FUNCTION BOOLEAN-OF-INTEGER(Z + 1 4) TO B.
           DISPLAY "  " B.
           DISPLAY "MINUS ONE".
           MOVE FUNCTION BOOLEAN-OF-INTEGER(Z - 1 4) TO B.
           DISPLAY "LENGTH ZERO".
           MOVE FUNCTION BOOLEAN-OF-INTEGER(1 L) TO B.
           STOP RUN.
