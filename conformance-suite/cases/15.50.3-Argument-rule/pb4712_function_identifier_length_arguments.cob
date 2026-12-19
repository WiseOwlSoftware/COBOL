*>--- conformance-case
*> id: pb4712_function_identifier_length_arguments
*> rules: [AR-15.50.3-1, AR-15.14.3-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> PB4712 - the legal side of the parenthesized-function refusals (pb4712-length-parenthesized-numeric-function,
      *> pb4712-length-parenthesized-boolean-function, pb4712-byte-length-parenthesized-numeric-function). ISO §2023:15.50.3 AR1 and
      *> §2023:15.14.3 AR1 admit "a data item of any class or category", and a function-identifier "references a temporary data item"
      *> (§2023:8.4.3.2.4 GR1), so each bare function below is a legal argument:
      *>   ABS(I2)                    - a copy of its argument's item, S9(4): 4 positions, 4 bytes (§2023:15.4.1, DOC-A.1-92);
      *>   BOOLEAN-OF-INTEGER(5 4)    - 4 boolean positions (§2023:15.50.4 RV1), occupying one byte (§2023:15.14.4 RV4);
      *>   UPPER-CASE(X9)             - an alphanumeric result of the argument's 9 positions (§2023:15.2 GR1).
      *> A parenthesis INSIDE the function's own argument list is not the argument's: ABS((I2)) is still a bare function.
      *> Each leg can fail by the argument's parentheses being read as the argument's own, or by the function-identifier arm losing the
      *> bare spelling that the parenthesized refusal now separates from it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4712ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH(FUNCTION ABS(I2))
           MOVE N TO N-E
           DISPLAY "L-ABS " N-E
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION ABS(I2))
           MOVE N TO N-E
           DISPLAY "B-ABS " N-E
           COMPUTE N = FUNCTION LENGTH(FUNCTION ABS((I2)))
           MOVE N TO N-E
           DISPLAY "L-ABS-P " N-E
           COMPUTE N = FUNCTION LENGTH(FUNCTION BOOLEAN-OF-INTEGER(5 4))
           MOVE N TO N-E
           DISPLAY "L-BOOL " N-E
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION BOOLEAN-OF-INTEGER(5 4))
           MOVE N TO N-E
           DISPLAY "B-BOOL " N-E
           COMPUTE N = FUNCTION LENGTH(FUNCTION UPPER-CASE(X9))
           MOVE N TO N-E
           DISPLAY "L-UPPER " N-E
           STOP RUN.
