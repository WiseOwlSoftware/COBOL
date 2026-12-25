*>--- conformance-case
*> id: suite14_linage_exception_name
*> rules: [GR-13.18.34.4-6, GR-14.6.13.1.6-T13.55,
*>    2014-GR-13.18.34.3-6, 2002-GR-13.16.32.3-6,
*>    2014-GR-14.6.12.1.5-T14.41, 2002-GR-14.5.12.1.5-T14.31,
*>    2014-GR-9.1.12.9-1]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.11, A.4.12]
*> source-format: free
*>---
      *> A LINAGE page size of zero sets EC-I-O-LINAGE at the OPEN and at
      *> every later WRITE. When execution continues with the next
      *> statement, LINAGE-COUNTER is 0 (§2023:13.18.34.4 GR6b,
      *> §2014:13.18.34.3 GR6): it is shown there and not in the
      *> declarative.
      *> The standard gives the condition no I-O status of its own, so
      *> the status is one of the implementor's, 9x (§2014:9.1.12.9 GR1):
      *> only its first character is shown.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPC ASSIGN TO "s14lexc.prt"
               FILE STATUS IS FS-C.
       DATA DIVISION.
       FILE SECTION.
       FD LPC LINAGE IS WS-SZ LINES.
       01 C-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SZ PIC 9(3) VALUE 0.
       01 FS-C  PIC XX  VALUE "??".
       01 LC-C  PIC 9(3).
01  LC-C-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EC-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE FILE LPC.
       EC-PARA.
           DISPLAY "EC-USE FS=" FS-C (1:1)
               " ST=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT LPC.
           DISPLAY "C-OPEN FS=" FS-C (1:1).
           PERFORM SHOW-LC.
           MOVE "AAAA" TO C-REC.
           WRITE C-REC.
           DISPLAY "C-W1 FS=" FS-C (1:1).
           PERFORM SHOW-LC.
           CLOSE LPC.
           STOP RUN.
       SHOW-LC.
           MOVE LINAGE-COUNTER OF LPC TO LC-C.
           MOVE LC-C TO LC-C-E.
           DISPLAY "LC=" LC-C-E.
