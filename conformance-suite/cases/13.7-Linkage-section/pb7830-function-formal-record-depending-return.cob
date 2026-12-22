      *>--- conformance-case
      *> id: pb7830-function-formal-record-depending-return
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." RETURN places the number of bytes of the record in
      *> the DEPENDING ON item of RECORD VARYING, here the formal L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT S ASSIGN TO "s.dat".
       DATA DIVISION.
       FILE SECTION.
       SD S RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS
          DEPENDING ON L-X.
       01 SR.
          05 SK PIC X(4).
          05 SQ PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       CONTINUE
       SORT S ON ASCENDING KEY SK
         INPUT PROCEDURE P2 OUTPUT PROCEDURE P3
       MOVE "DONE" TO L-R
       GOBACK.
       P2.
           MOVE "ABC" TO SR RELEASE SR.
       P3.
           RETURN S  AT END CONTINUE END-RETURN.
       END FUNCTION PB7830F10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 6.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F10(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M10.
