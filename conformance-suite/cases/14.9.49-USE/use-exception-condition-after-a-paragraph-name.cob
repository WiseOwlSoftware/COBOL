      *>--- conformance-case
      *> id: use-exception-condition-after-a-paragraph-name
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
      *> 3 (exception-name): a paragraph-name stands between the
      *> section header and the USE statement. Fails if only the
      *> statement of format 1 is checked for its place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UREFP3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS UREFP3K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UREFP3.TXT".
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
           USE BEFORE REPORTING D1.
       R-P.
           DISPLAY "R-P".
       R-Q.
           PERFORM R-P.
       C-S SECTION.
       C-0.
<<         USE AFTER EXCEPTION CONDITION EC-SIZE.
       C-P.
           DISPLAY "C-P".
       C-Q.
           PERFORM C-P.
       O-S SECTION.
           USE AFTER EXCEPTION OBJECT UREFP3K.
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
       END PROGRAM UREFP3.
       IDENTIFICATION DIVISION.
       CLASS-ID. UREFP3K.
       END CLASS UREFP3K.
