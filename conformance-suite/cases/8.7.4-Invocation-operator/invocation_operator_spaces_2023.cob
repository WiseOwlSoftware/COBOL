*>--- conformance-case
*> id: invocation_operator_spaces_2023
*> rules: [SR-8.7.4-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.7.4: the invocation operator :: is preceded and
*> followed by a separator space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430SPX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430SPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430SPC.
       01 W  PIC X(8).
       01 W4 PIC X(4).
       01 N  PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430SPC "NEW" RETURNING A1.
           MOVE A1
               :: "GETNAME" TO W.
           DISPLAY "1=" W.
           MOVE SPACES TO W.
           MOVE A1 ::
               "GETNAME" TO W.
           DISPLAY "2=" W.
           MOVE A1 :: "SUM2" (3 4) TO N.
           MOVE N TO N-E
           DISPLAY "3=" N-E.
           MOVE A1 :: "SUM2" (5, 6) TO N.
           MOVE N TO N-E
           DISPLAY "4=" N-E.
           MOVE "AB"
               & "C" &
               "D" TO W4.
           DISPLAY "5=" W4.
           STOP RUN.
       END PROGRAM PB1430SPX3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430SPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(7).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       METHOD-ID. SUM2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A   PIC 9(4).
       01 LK-B   PIC 9(4).
       01 LK-RES PIC 9(4).
       PROCEDURE DIVISION USING LK-A LK-B RETURNING LK-RES.
       MAIN.
           ADD LK-A LK-B GIVING LK-RES.
       END METHOD SUM2.
       END OBJECT.
       END CLASS PB1430SPC.
