      *>--- conformance-case
      *> id: pb7830_function_formal_set_condition_subordinate
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." An item subordinate to a group formal is not a
      *> formal parameter: the formal is the data-name the USING phrase
      *> writes, and SR4 b) of the same clause says "subordinate to"
      *> when it means that. L-ON is the condition-name of L-S,
      *> subordinate to L-X: SET stores YYYY, which the caller sees
      *> through the BY REFERENCE argument.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F13.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X.
          05 L-S PIC X(4).
             88 L-ON VALUE "YYYY".
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       SET L-ON TO TRUE
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F13(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M13.
