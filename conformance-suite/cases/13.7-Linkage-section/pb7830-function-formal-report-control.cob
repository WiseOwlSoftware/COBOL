      *>--- conformance-case
      *> id: pb7830-function-formal-report-control
      *> rules: [SR-13.7.3-5, 2014-SR-13.7.2-5, 2002-SR-13.6.2-5]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR5 (§2014:13.7.2, §2002:13.6.2): "A formal
      *> parameter of a function shall not be used as a receiving
      *> operand." A control break prints a control footing with the
      *> prior control values, which GENERATE and TERMINATE make
      *> available in the control data items (§2023:13.18.16.4 GR4),
      *> here the formal L-X.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7830F12.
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
       RD RP CONTROL IS L-X.
       01 DL TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "A".
       01 CFT TYPE CF L-X LINE PLUS 1.
           02 COLUMN 1 PIC X(4) SOURCE L-X.
       PROCEDURE DIVISION USING  L-X RETURNING L-R.
       P1.
       OPEN OUTPUT F INITIATE RP GENERATE DL
       MOVE "NEWK" TO W-S GENERATE DL
       TERMINATE RP CLOSE F
       MOVE "DONE" TO L-R
       GOBACK.
       END FUNCTION PB7830F12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7830F12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MOVE FUNCTION PB7830F12(A) TO R
       DISPLAY "A=[" A "]"
       DISPLAY R
       STOP RUN.
       END PROGRAM PB7830M12.
