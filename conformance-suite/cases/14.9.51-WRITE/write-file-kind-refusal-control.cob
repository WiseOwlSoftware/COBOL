      *>--- conformance-case
      *> id: write-file-kind-refusal-control
      *> rules: [SR-14.9.51.3-12, 2014-SR-14.9.47.2-12,
      *>     2002-SR-14.8.47.2-12]
      *> accept: {from: 2002}
      *> requires: [A.4.11, A.4.13]
      *> source-format: fixed
      *>---
      *> The legal twin of a WRITE to a report file or a sort-merge
      *> file (ISO 14.9.51.3 SR12).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WKOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C4WKOKF.dat".
           SELECT RPF ASSIGN TO "C4WKOKRPF.dat".
           SELECT SW ASSIGN TO "C4WKOKSW.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       FD RPF REPORT IS RPT.
       SD SW.
       01 SW-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       REPORT SECTION.
       RD RPT.
       01 LN TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F.
           WRITE FILE F FROM W10.
           WRITE F-REC FROM W10.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
