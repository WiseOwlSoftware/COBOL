      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-other-fatal
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-RANGE-INSPECT-SIZE  the item does not change.
      *> EC-REPORT-INACTIVE  the GENERATE is not executed.
      *> EC-REPORT-ACTIVE  the second INITIATE is not executed.
      *> EC-DATA-PTR-NULL  the based item at NULL is not read and the
      *>     run unit ends: the last DISPLAY is not reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a163f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 R PIC X(6) VALUE "abcabc".
       01 X PIC X(2) VALUE "ab".
       01 Y PIC X(3) VALUE "xyz".
       01 B PIC X(3) BASED.
       REPORT SECTION.
       RD RP PAGE LIMIT 20 LINES.
       01 D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 SOURCE A.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT R REPLACING ALL X BY Y.
           DISPLAY "INSPECT " R.
           OPEN OUTPUT F.
           GENERATE D.
           DISPLAY "GENERATE GOES ON".
           INITIATE RP.
           INITIATE RP.
           DISPLAY "INITIATE GOES ON".
           TERMINATE RP.
           CLOSE F.
           MOVE B TO R.
           DISPLAY "NOT REACHED".
           STOP RUN.
