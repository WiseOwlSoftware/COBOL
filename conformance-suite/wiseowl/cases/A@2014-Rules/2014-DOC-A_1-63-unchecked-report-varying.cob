      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-report-varying
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-REPORT-VARYING, FROM -1.5 BY 1.5. The line is printed, and
      *>   the counter takes the integer part of each value: -1, 0, 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a63b1.rpt".
           SELECT C ASSIGN TO "d14a63b1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       FD C.
       01 CR PIC X.
       WORKING-STORAGE SECTION.
       01 HF PIC S9V9 VALUE -1.5.
       01 EOF PIC X VALUE "N".
       01 B PIC X(12) VALUE SPACES.
       01 I PIC 99 VALUE 0.
       REPORT SECTION.
       RD RP.
       01 D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
          05 COLUMN PLUS 2 PIC -9 OCCURS 3
             VARYING VX FROM HF BY 1.5 SOURCE VX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           INITIATE RP.
           GENERATE D.
           TERMINATE RP.
           CLOSE F.
           OPEN INPUT C.
           PERFORM UNTIL EOF = "Y"
               READ C AT END MOVE "Y" TO EOF
                   NOT AT END
                       IF CR NOT < SPACE
                           ADD 1 TO I
                           MOVE CR TO B (I:1)
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE C.
           DISPLAY "[" B "]".
           STOP RUN.
