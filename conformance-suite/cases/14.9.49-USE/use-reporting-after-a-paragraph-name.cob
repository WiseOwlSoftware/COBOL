      *>--- conformance-case
      *> id: use-reporting-after-a-paragraph-name
      *> rules: [SR-14.9.49.3-1, 2014-SR-14.9.45.2-1,
      *>     2002-SR-14.8.45.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-references-each-format-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR1, under ALL FORMATS: "A USE statement, when
      *> present, shall immediately follow a section header in the
      *> declaratives portion of the procedure division and shall appear
      *> in a sentence by itself." The marked line breaks it in format
      *> 2 (reporting): a paragraph-name stands between the
      *> section header and the USE statement. Fails if only the
      *> statement of format 1 is checked for its place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UREFP2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS UREFP2K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UREFP2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-S SECTION.
       R-0.
<<         USE BEFORE REPORTING D1.
       R-P.
           DISPLAY "R-P".
       R-Q.
           PERFORM R-P.
       C-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       C-P.
           DISPLAY "C-P".
       C-Q.
           PERFORM C-P.
       O-S SECTION.
           USE AFTER EXCEPTION OBJECT UREFP2K.
       O-P.
           DISPLAY "O-P".
       O-Q.
           PERFORM O-P.
       O-R.
           PERFORM C-P.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           PERFORM R-P.
       M-2.
           PERFORM C-P.
       M-3.
           PERFORM O-P.
       M-4.
           STOP RUN.
       M-END.
           CONTINUE.
       END PROGRAM UREFP2.
       IDENTIFICATION DIVISION.
       CLASS-ID. UREFP2K.
       END CLASS UREFP2K.
