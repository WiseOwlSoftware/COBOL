*>--- conformance-case
*> id: pb1137-invoke-by-reference-page-counter-control
*> rules: [SR-14.9.23.3-11, 2014-SR-14.9.22.2-9, SR-14.9.23.3-9,
*>    2002-SR-14.8.22.2-9]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of
*> pb1137-invoke-by-reference-page-counter:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N1K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb1137n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N1K.
       01 N4 PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 DC COLUMN 1 PIC 9(4) SOURCE N4.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N1K "NEW" RETURNING O.
           OPEN OUTPUT RPTF.
           INITIATE RPT.
           INVOKE O "TAKEPC" USING BY REFERENCE N4.
           TERMINATE RPT.
           CLOSE RPTF.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1137N1-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N1K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEPC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9(4).
       PROCEDURE DIVISION USING LP.
           MOVE 5 TO LP.
       END METHOD TAKEPC.
       END OBJECT.
       END CLASS PB1137N1K.
