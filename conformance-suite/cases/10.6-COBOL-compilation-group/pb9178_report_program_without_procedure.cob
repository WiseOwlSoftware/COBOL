      *>--- conformance-case
      *> id: pb9178_report_program_without_procedure
      *> rules: [FMT-10.6.1, GR-14.2.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The general format of a program definition prints its
      *> procedure division in brackets (10.6.1), so a program that
      *> describes a report and has no procedure division is legal.
      *> One whose procedure division is the header alone has no
      *> statement either. Execution begins with the first statement
      *> of the procedure division (14.2.3 GR1); the called program
      *> has none, so each CALL returns to the caller.
      *>   cite.py --check "§2023:14.2.3 GR1" "Execution begins with
      *>   the first statement of the procedure division, excluding
      *>   declaratives" -> OK
      *> Legs: PB9178N has no procedure division, PB9178H the header
      *> alone; each describes a report with a control and a sum
      *> counter, and an indexed file, and uses neither. PB9178N is
      *> called twice: its second activation finds the first one's
      *> file connectors and report and returns again.
      *> How it can fail: the compiler lays out the report but leaves
      *> out what the statements of the program would have used, and
      *> the program does not build; or a CALL does not return, and a
      *> line is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9178M.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB9178N".
           DISPLAY "BACK 1".
           CALL "PB9178N".
           DISPLAY "BACK 2".
           CALL "PB9178H".
           DISPLAY "BACK 3".
           STOP RUN.
       END PROGRAM PB9178M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9178N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB9178N.TXT".
           SELECT IXF ASSIGN TO "PB9178N.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       FD  IXF.
       01  IX-REC.
           02  IX-KEY PIC X(4).
           02  IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES HEADING 1
           FIRST DETAIL 2 LAST DETAIL 15.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE IS WS-A.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A.
       END PROGRAM PB9178N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9178H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB9178H.TXT".
           SELECT IXF ASSIGN TO "PB9178H.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       FD  IXF.
       01  IX-REC.
           02  IX-KEY PIC X(4).
           02  IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES HEADING 1
           FIRST DETAIL 2 LAST DETAIL 15.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE IS WS-A.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       END PROGRAM PB9178H.
