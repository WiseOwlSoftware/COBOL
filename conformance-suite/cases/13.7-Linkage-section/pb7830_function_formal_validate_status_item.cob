      *>--- conformance-case
      *> id: pb7830_function_formal_validate_status_item
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." The subject of the VALIDATE-STATUS clause is a
      *> WORKING-STORAGE item; the formal L-X is not stored into. W-V
      *> holds ABCD and is numeric, so VALIDATE stores the ERROR
      *> literal.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F18.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       01 W-V PIC 9(4).
       01 W-VX REDEFINES W-V PIC X(4).
       01 W-ST PIC X(4) VALIDATE-STATUS IS "EROR" WHEN ERROR
          FOR W-V.
       LINKAGE SECTION.
       01 L-X PIC X(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       MOVE "ABCD" TO W-VX VALIDATE W-V DISPLAY "ST=" W-ST
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F18.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M18.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F18(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M18.
