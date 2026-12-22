      *>--- conformance-case
      *> id: pb7691_boolean_receiver_checks_content_2002
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR4 d: "If the content of the sending operand
      *> would result in a false value in a boolean class condition,
      *> the EC-DATA-INCOMPATIBLE exception condition is set to exist".
      *> 1) alphanumeric and national "1X2" to a boolean item, usage
      *>    display and bit, raise it; 2) GR4 b 1, the same for a numeric
      *>    receiver; 3) the content "101" does not, and is moved.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7691A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AX   PIC X(3) VALUE "1X2".
       01 NX   PIC N(3) VALUE N"1X2".
       01 AG   PIC X(3) VALUE "101".
       01 NG   PIC N(3) VALUE N"101".
       01 BD   PIC 1(3).
       01 BB   PIC 1(3) USAGE BIT.
       01 N3   PIC 9(3).
       01 SHOWN PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1.
           DISPLAY "  INCOMPATIBLE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "X TO DISPLAY".
           MOVE AX TO BD.
           DISPLAY "X TO BIT".
           MOVE AX TO BB.
           DISPLAY "N TO DISPLAY".
           MOVE NX TO BD.
           DISPLAY "N TO BIT".
           MOVE NX TO BB.
           DISPLAY "X TO NUMERIC".
           MOVE AX TO N3.
           MOVE AG TO BD.
           MOVE BD TO SHOWN.
           DISPLAY "VALID " SHOWN.
           MOVE NG TO BB.
           MOVE BB TO SHOWN.
           DISPLAY "VALID " SHOWN.
           STOP RUN.
