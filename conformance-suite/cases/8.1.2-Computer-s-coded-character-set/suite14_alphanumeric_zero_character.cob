      *>--- conformance-case
      *> id: suite14_alphanumeric_zero_character
      *> rules: [2014-GR-8.1.1-p12, GR-8.1.2-p12]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.1.1 (§2023:8.1.2): "There shall be a single
      *> alphanumeric coded character value used for the figurative
      *> constant ZERO, corresponding to the picture editing symbol
      *> '0', and used for the numeric digit '0'."
      *> The second character of X1 is the editing character, that of
      *> D1 a digit, that of Z1 the figurative constant. All three are
      *> equal, and equal to the literal "0".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5D4EB4B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X0X.
       01  D1 PIC 9(3) VALUE 105.
       01  Z1 PIC X(3) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO X1
           IF X1 (2:1) = D1 (2:1) DISPLAY "EDITING AND DIGIT" END-IF
           IF X1 (2:1) = ZERO DISPLAY "EDITING AND ZERO" END-IF
           IF D1 (2:1) = ZERO DISPLAY "DIGIT AND ZERO" END-IF
           IF Z1 (2:1) = "0" DISPLAY "ZERO AND LITERAL" END-IF
           IF D1 (2:1) = "0" DISPLAY "DIGIT AND LITERAL" END-IF
           DISPLAY X1
           STOP RUN.
