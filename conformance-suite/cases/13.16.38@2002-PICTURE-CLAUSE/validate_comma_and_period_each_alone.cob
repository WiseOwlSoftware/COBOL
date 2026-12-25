      *>--- conformance-case
      *> id: validate_comma_and_period_each_alone
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR14 (§2014:13.18.40.3 GR14, §2023:13.18.40.4
      *> GR15): the symbol ',' is a character position "that will be
      *> checked to contain" the character comma, where it is neither
      *> part of floating insertion editing nor of zero suppression, and
      *> the symbol '.' one that will be checked to contain the character
      *> period.
      *> C-X is PIC 9,999 and P-X is PIC 99.99. Each has its symbol in
      *> the first content, and in the second and the third one of the
      *> two has the other symbol in that position, with every digit
      *> right. DECIMAL-POINT IS COMMA is not specified.
      *> A compiler that does not check the comma has no error in line 2,
      *> and one that does not check the period none in line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CVCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  C-X PIC 9,999.
           05  P-X PIC 99.99.
       01  REC-X REDEFINES REC PIC X(10).
       01  ST.
           05  S-C PIC X(7)
               VALIDATE-STATUS IS "ERROR" WHEN ERROR ON FORMAT
                  FOR C-X
               VALIDATE-STATUS IS "VALID" WHEN NO ERROR ON FORMAT
                  FOR C-X.
           05  S-P PIC X(5)
               VALIDATE-STATUS IS "ERROR" WHEN ERROR ON FORMAT
                  FOR P-X
               VALIDATE-STATUS IS "VALID" WHEN NO ERROR ON FORMAT
                  FOR P-X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1,23412.34" TO REC-X
           PERFORM CHECK-P
           MOVE "1.23412.34" TO REC-X
           PERFORM CHECK-P
           MOVE "1,23412,34" TO REC-X
           PERFORM CHECK-P
           STOP RUN.
       CHECK-P.
           MOVE ALL "?" TO ST
           VALIDATE REC
           DISPLAY REC-X " " ST.
