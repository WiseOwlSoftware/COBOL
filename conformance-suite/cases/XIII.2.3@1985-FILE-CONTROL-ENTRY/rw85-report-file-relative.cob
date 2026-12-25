      *>--- conformance-case
      *> id: rw85-report-file-relative
      *> rules: [1985-GR-XIII.2.3.4-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the ORGANIZATION clause and the REPORT clause of the
      *>    file are in the source",
      *>    conflict: "the ORGANIZATION clause of PRT, which makes it
      *>    a relative file, and its file description entry, which
      *>    makes it a report file"}
      *> control: rw85-report-file-clauses-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.4 GR4: "A report file has sequential
      *> organization." The first marked line gives the report file
      *> relative organization; the second one is its file description
      *> entry. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RF01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RF01.TXT"
<<             ORGANIZATION IS RELATIVE.
           SELECT OTH ASSIGN TO "SE85RF01.DAT".
       I-O-CONTROL.
           SAME AREA FOR PRT OTH.
       DATA DIVISION.
       FILE SECTION.
<<     FD  PRT REPORT IS R1.
       FD  OTH.
       01  OTH-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
