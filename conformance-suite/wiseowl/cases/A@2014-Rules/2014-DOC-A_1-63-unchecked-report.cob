      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-report
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-REPORT-FILE-MODE, EC-REPORT-INACTIVE, EC-REPORT-ACTIVE  the
      *>     statement is not executed.
      *> EC-REPORT-VARYING  from 1.5 by 1 the counter is 1, then 2.
      *> EC-REPORT-SUM-SIZE  60 + 60 in PIC 99: the item is spaces.
      *> The report is two details "60 1 2" and "T", 4 spaces, "U"; the
      *>     bytes that are no graphic characters are left out.
      *> EC-I-O-LINAGE  status 90 for the OPEN and for the WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a163f.dat".
           SELECT C ASSIGN TO "d14a163f.dat".
           SELECT L ASSIGN TO "d14a163fl.dat" FILE STATUS IS SL.
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       FD C.
       01 CR PIC X.
       FD L LINAGE IS PL LINES.
       01 LR PIC X(4).
       WORKING-STORAGE SECTION.
       01 PL PIC 99 VALUE 0.
       01 SL PIC XX.
       01 E PIC X VALUE "N".
       01 B PIC X(30) VALUE SPACES.
       01 I PIC 99 VALUE 0.
       01 N PIC 99 VALUE 60.
       01 HF PIC 9V9 VALUE 1.5.
       REPORT SECTION.
       RD RP CONTROL IS FINAL.
       01 D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 99 SOURCE N.
          05 COLUMN PLUS 2 PIC 9 OCCURS 2
             VARYING VX FROM HF BY 1 SOURCE VX.
       01 CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "T".
          05 COLUMN 3 PIC 99 SUM N.
          05 COLUMN 6 PIC X VALUE "U".
       PROCEDURE DIVISION.
       MAIN-P.
           INITIATE RP
           DISPLAY "FILE-MODE"
           OPEN OUTPUT F
           GENERATE D
           DISPLAY "INACTIVE GENERATE"
           TERMINATE RP
           DISPLAY "INACTIVE TERMINATE"
           INITIATE RP
           GENERATE D
           INITIATE RP
           DISPLAY "ACTIVE"
           GENERATE D
           TERMINATE RP
           CLOSE F
           OPEN INPUT C
           PERFORM UNTIL E = "Y"
               READ C AT END MOVE "Y" TO E
                   NOT AT END
                       IF CR NOT < SPACE
                           ADD 1 TO I
                           MOVE CR TO B (I:1)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE C
           DISPLAY "REPORT [" B "]"
           OPEN OUTPUT L
           DISPLAY "LINAGE OPEN " SL
           MOVE "AAAA" TO LR
           WRITE LR
           DISPLAY "LINAGE WRITE " SL
           CLOSE L
           DISPLAY "LINAGE CLOSE " SL
           STOP RUN.
