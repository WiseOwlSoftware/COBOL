      *>--- conformance-case
      *> id: pb7830_function_formal_report_control_item
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." The control data item is a WORKING-STORAGE item, so
      *> GENERATE and TERMINATE store the prior control there.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT F ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "WXYZ".
       01 W-N PIC 9(4) VALUE 7.
       LINKAGE SECTION.
       01 L-X PIC X(4).
       01 L-R PIC X(4).
       REPORT SECTION.
       RD RP CONTROL IS W-S.
       01 DL TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "A".
       01 CFT TYPE CF W-S LINE PLUS 1.
           02 COLUMN 1 PIC X(4) SOURCE W-S.
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       OPEN OUTPUT F INITIATE RP GENERATE DL
       MOVE "NEWK" TO W-S GENERATE DL
       TERMINATE RP CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F19.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M19.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F19(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M19.
