*>--- conformance-case
*> id: pb6713-counter-qualified-by-file-name
*> rules: [SR-8.4.2.2.3-9, SR-8.4.3.15.3-2]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6713 - ISO 8.4.2.2.3 SR9: the qualifier of LINE-COUNTER shall be a report-name (1985 XIII.3.5.3 SR3: report-name-1
      *> is the highest permissible qualifier). P1 is a FILE-name, so the reference is a qualification violation, COBOL2729, whose
      *> message says a file-name cannot qualify the counter rather than explaining GLOBAL report scope.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6713N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6713n1a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF P1.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE P1.
           STOP RUN.
