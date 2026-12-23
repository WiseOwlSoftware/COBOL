      *>--- conformance-case
      *> id: 2002-FMT-15_21_1
      *> rules: [2002-FMT-15.21.1, 2002-RV-15.21.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21.1: FUNCTION DISPLAY-OF ( argument-1 [ argument-2
      *> ] ). Without and with argument-2, characters that have an
      *> alphanumeric representation come back as it. §2002:15.21.3
      *> 2): with argument-2 "the alphanumeric substitution character
      *> is returned for each national character in argument-1 that
      *> has no corresponding alphanumeric character representation."
      *> N-W is the character of UCS-4 position 19991, an ideograph.
      *> Whether it has one is the implementor's, so the last value
      *> is either the substitution character or a representation
      *> that NATIONAL-OF turns back into N-W; nothing else is right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPOF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ UCS-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET UCS-SEQ FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-S PIC N(3) VALUE N"XYZ".
       01 N-W PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (19991) TO N-W
           IF FUNCTION DISPLAY-OF (N-S) = "XYZ"
               DISPLAY "ONE ARGUMENT OK"
           ELSE
               DISPLAY "ONE ARGUMENT WRONG"
           END-IF
           IF FUNCTION DISPLAY-OF (N-S "#") = "XYZ"
               DISPLAY "TWO ARGUMENTS OK"
           ELSE
               DISPLAY "TWO ARGUMENTS WRONG"
           END-IF
           IF FUNCTION DISPLAY-OF (N-W "#") = "#" OR FUNCTION
                  NATIONAL-OF (FUNCTION DISPLAY-OF (N-W "#")) = N-W
               DISPLAY "SUBSTITUTION OK"
           ELSE
               DISPLAY "SUBSTITUTION WRONG"
           END-IF
           STOP RUN.
