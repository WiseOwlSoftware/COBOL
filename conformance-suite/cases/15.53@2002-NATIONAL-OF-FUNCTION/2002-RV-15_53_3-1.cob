      *>--- conformance-case
      *> id: 2002-RV-15_53_3-1
      *> rules: [2002-RV-15.53.3-1, 2002-RV-15.53.3-2,
      *>    2002-RV-15.53.3-4,
      *>    RV-15.66.4-1, 2014-RV-15.61.3-1, RV-15.66.4-2,
      *>    RV-15.66.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.53.3 1): "A character string is returned with each
      *> alphanumeric character in argument-1 converted to its
      *> corresponding national coded character set representation."
      *> 4): its length "is the number of character positions of
      *> usage national required to hold the converted argument":
      *> three for XYZ, one for one character. 2): with argument-2
      *> "each character in argument-1 that has no corresponding
      *> national representation is converted to the substitution
      *> character specified by argument-2." HIGH-VALUE is the
      *> character of the highest position in the native sequence;
      *> whether it has one is the implementor's, so the last value
      *> is either the substitution character or a character that
      *> DISPLAY-OF turns back into that character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-S PIC X(3) VALUE "XYZ".
       01 A-W PIC X(1) VALUE HIGH-VALUE.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION NATIONAL-OF (A-S) = N"XYZ" AND FUNCTION
                  NATIONAL-OF (A-S N"#") = N"XYZ"
               DISPLAY "CONVERSION OK"
           ELSE
               DISPLAY "CONVERSION WRONG"
           END-IF
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF (A-S)) = 3 AND
                  FUNCTION LENGTH (FUNCTION NATIONAL-OF ("Q")) = 1
               DISPLAY "LENGTH OK"
           ELSE
               DISPLAY "LENGTH WRONG"
           END-IF
           IF FUNCTION NATIONAL-OF (A-W N"#") = N"#" OR FUNCTION
                  DISPLAY-OF (FUNCTION NATIONAL-OF (A-W N"#")) = A-W
               DISPLAY "SUBSTITUTION OK"
           ELSE
               DISPLAY "SUBSTITUTION WRONG"
           END-IF
           STOP RUN.
