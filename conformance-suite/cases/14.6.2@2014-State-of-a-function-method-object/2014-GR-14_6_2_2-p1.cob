      *>--- conformance-case
      *> id: 2014-GR-14_6_2_2-p1
      *> rules: [2014-GR-14.6.2.2-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.3, 2014-A.4.4, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.2 p1 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2014 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2014 r32 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ISC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ISC.
       01 B USAGE OBJECT REFERENCE ISC.
       PROCEDURE DIVISION.
           INVOKE ISC "NEW" RETURNING A
           INVOKE A "PROBE"
           INVOKE ISC "NEW" RETURNING B
           INVOKE B "PROBE"
           INVOKE ISC "PROBE"
           INVOKE ISC "PROBE"
           STOP RUN.
       END PROGRAM ISMAIN.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. ISC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ISOF.TMP" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 V PIC X(3) VALUE "VAL".
       01 DL PIC X DYNAMIC LENGTH LIMIT 8.
       01 DV PIC X DYNAMIC LENGTH LIMIT 8 VALUE "PQ".
       01 T.
          05 TE PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 5
             INITIALIZED.
       01 BI PIC X BASED.
       01 L1 PIC X.
       01 L2 PIC X.
       01 C PIC Z9.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PROBE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       D-P.
           DISPLAY "BASED NULL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           MOVE FUNCTION LENGTH (DL) TO L1
           MOVE FUNCTION LENGTH (DV) TO L2
           MOVE CAP TO C
           DISPLAY "FACTORY " V " LEN " L1 " " L2 " CAP " C 
               " T2 [" TE (2) "]"
           CLOSE F
           DISPLAY "CLOSE " FS
           MOVE "Y" TO BI
           ALLOCATE BI
           MOVE "Y" TO BI
           DISPLAY "BI " BI
           MOVE "CHG" TO V
           MOVE "ABC" TO DL DV
           MOVE "7" TO TE (2) TE (4)
           OPEN OUTPUT F
           EXIT METHOD.
       END METHOD PROBE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ISOO.TMP" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 V PIC X(3) VALUE "VAL".
       01 DL PIC X DYNAMIC LENGTH LIMIT 8.
       01 DV PIC X DYNAMIC LENGTH LIMIT 8 VALUE "PQ".
       01 T.
          05 TE PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 5
             INITIALIZED.
       01 BI PIC X BASED.
       01 L1 PIC X.
       01 L2 PIC X.
       01 C PIC Z9.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PROBE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       D-P.
           DISPLAY "BASED NULL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           MOVE FUNCTION LENGTH (DL) TO L1
           MOVE FUNCTION LENGTH (DV) TO L2
           MOVE CAP TO C
           DISPLAY "OBJECT " V " LEN " L1 " " L2 " CAP " C 
               " T2 [" TE (2) "]"
           CLOSE F
           DISPLAY "CLOSE " FS
           MOVE "Y" TO BI
           ALLOCATE BI
           MOVE "Y" TO BI
           DISPLAY "BI " BI
           MOVE "CHG" TO V
           MOVE "ABC" TO DL DV
           MOVE "7" TO TE (2) TE (4)
           OPEN OUTPUT F
           EXIT METHOD.
       END METHOD PROBE.
       END OBJECT.
       END CLASS ISC.
