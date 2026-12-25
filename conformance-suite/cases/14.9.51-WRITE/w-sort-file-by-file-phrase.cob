      *>--- conformance-case
      *> id: w-sort-file-by-file-phrase
      *> rules: [SR-14.9.51.3-12, 2014-SR-14.9.47.2-12,
      *>     2002-SR-14.8.47.2-12, 2002-SR-13.3.5.2-3,
      *>    2014-SR-13.4.5.2-3, SR-13.4.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-file-kind-refusal-control
      *> requires: [A.4.11, A.4.13]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "The file description entry associated with the
      *> write file shall not contain the REPORT clause and shall not
      *> be a sort-merge file description entry." The marked line
      *> breaks it: SW is described by a sort-merge file description
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WSDF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C4WSDFF.dat".
           SELECT RPF ASSIGN TO "C4WSDFRPF.dat".
           SELECT SW ASSIGN TO "C4WSDFSW.dat".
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
<<         WRITE FILE SW FROM W10.
           WRITE F-REC FROM W10.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
