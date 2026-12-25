*>--- conformance-case
*> id: l1-file-collating-key-subscripted-control
*> rules: [SR-12.4.5.7.3-6, FMT-12.4.5.7.2, 2014-SR-12.4.4.6.2-6]
*> accept: {from: 2014}
*> requires: [A.3-41]
*> source-format: free
*>---
*> The control of l1-file-collating-key-subscripted:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1COLK06K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "l1colk06K.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE OF IX-KEY IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(1).
          05 IX-DATA PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           CLOSE IXF.
           STOP RUN.
