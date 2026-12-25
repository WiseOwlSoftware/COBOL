*>--- conformance-case
*> id: message-tag-refused-merge-key-control
*> rules: [SR-14.9.24.3-4]
*> accept: {from: 2023}
*> source-format: free
*> requires: [A.3-4]
*>---
*> The control of
*> message-tag-refused-merge-key:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTMERGEK-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mtmergek.tmp".
           SELECT MI1 ASSIGN TO "mtmergek1.dat".
           SELECT MI2 ASSIGN TO "mtmergek2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SMT USAGE MESSAGE-TAG.
       01 SMK PIC 9(8).
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY SMK USING MI1 MI2
               OUTPUT PROCEDURE IS PO
           DISPLAY "OK"
           STOP RUN.
       PO.
           DISPLAY "PO".
