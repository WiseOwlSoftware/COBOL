*>--- conformance-case
*> id: pb1193-rewrite-global-record-local-fd-control
*> rules: [SR-13.18.27.3-3, SR-14.9.35.3-3, 2014-SR-13.18.27.2-3,
*>    2014-SR-14.9.33.2-3, 2002-SR-14.8.33.2-4]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> The control of
*> pb1193-rewrite-global-record-local-fd:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB1193N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
    MOVE "AAAAA" TO R1
    WRITE R1
    CLOSE F1
    OPEN I-O F1
    READ F1 AT END CONTINUE END-READ
           CALL "PB1193N2C"
           CLOSE F1
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1193N2C.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           REWRITE R1
           EXIT PROGRAM.
       END PROGRAM PB1193N2C.
       END PROGRAM PB1193N2-C.
