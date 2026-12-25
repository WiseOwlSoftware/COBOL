*>--- conformance-case
*> id: g2023-apply-commit-in-instance-definition-control
*> rules: [SR-12.4.6.3.3-6, SR-9.1.18.6-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-apply-commit-in-instance-definition:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB3338F6BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338F6BK.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB3338F6BK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338F6MBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB3338F6MBK.
