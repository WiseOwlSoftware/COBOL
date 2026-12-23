      *>--- conformance-case
      *> id: pb7920-default-function
      *> rules: [SR-13.18.17.3-2, GR-13.18.17.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.3 SR2 (§2002:13.16.16.2): "Literal-1 or
      *> the data item referenced by identifier-1 shall be valid as a
      *> sending operand for a MOVE statement". The item a
      *> function-identifier references is one. V1 and V2 are spaces,
      *> so VALIDATE moves their defaults to the DESTINATION items:
      *> the upper case of "abc", and the function's value 7.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7920FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION PB7920FA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920DF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7920FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  V1 PIC X(3) DEFAULT IS FUNCTION UPPER-CASE("abc")
               DESTINATION IS W1.
           05  V2 PIC X(1) DEFAULT IS FUNCTION PB7920FA
               DESTINATION IS W2.
       01  W1 PIC X(3) VALUE "old".
       01  W2 PIC X(1) VALUE "o".
       PROCEDURE DIVISION.
           MOVE SPACES TO G
           VALIDATE G
           DISPLAY "W1=" W1 " W2=" W2
           STOP RUN.
       END PROGRAM PB7920DF.
