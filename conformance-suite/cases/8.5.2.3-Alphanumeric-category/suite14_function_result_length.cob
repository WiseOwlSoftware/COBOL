      *>--- conformance-case
      *> id: suite14_function_result_length
      *> rules: [GR-8.5.2.3-4, GR-8.5.2.5-4, GR-8.5.2.10-4,
      *>    2014-GR-8.5.2.2-4, 2014-GR-15.2-1, 2014-GR-15.2-2,
      *>    2014-GR-15.2-3, 2014-RV-15.12.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The result of a function is a data item of the class its type
      *> gives it (§2014:15.2 GR1 to GR3), so it can be the argument of
      *> FUNCTION LENGTH, which returns its number of character or
      *> boolean positions: three for UPPER-CASE and NATIONAL-OF of a
      *> three-character item, and argument-2 for BOOLEAN-OF-INTEGER. 5
      *> in eight boolean positions is 00000101.
      *> The sizes of integer and numeric results are the implementor's
      *> and are not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FRLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "abc".
       01  B PIC 1(8).
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (FUNCTION UPPER-CASE (W)) TO E.
           DISPLAY "ALPHANUMERIC " E " " FUNCTION UPPER-CASE (W).
           MOVE FUNCTION LENGTH (FUNCTION NATIONAL-OF (W)) TO E.
           DISPLAY "NATIONAL " E.
           IF FUNCTION NATIONAL-OF (W) = N"abc"
               DISPLAY "NATIONAL EQ"
           END-IF.
           MOVE FUNCTION LENGTH (FUNCTION BOOLEAN-OF-INTEGER (5, 16))
               TO E.
           DISPLAY "BOOLEAN " E.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (5, 8) TO B.
           IF B = B"00000101" DISPLAY "BOOLEAN EQ" END-IF.
           STOP RUN.
