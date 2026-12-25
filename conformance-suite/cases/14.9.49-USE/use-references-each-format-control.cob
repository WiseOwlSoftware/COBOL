      *>--- conformance-case
      *> id: use-references-each-format-control
      *> rules: [SR-14.9.49.3-1, 2014-SR-14.9.45.2-1,
      *>    2002-SR-14.8.45.2-1,
      *>    SR-14.9.49.3-3, 2014-SR-14.9.45.2-3,
      *>    2002-SR-14.8.45.2-3,
      *>    SR-14.9.49.3-4, 2014-SR-14.9.45.2-4,
      *>    2002-SR-14.8.45.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR3 and SR4 stand under ALL FORMATS. The legal
      *> twin of the refused references in declaratives of the formats 2
      *> (reporting), 3 (exception-name) and 4 (exception-object): each
      *> section refers by PERFORM to a paragraph of its own, that of
      *> format 4 also to one of another section, and the nondeclarative
      *> procedures refer to each by PERFORM.
      *> Each USE statement stands right after its section header (SR1),
      *> as the legal twin of those that follow a paragraph-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UREFOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS UREFOKK.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UREFOK.TXT".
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
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       C-P.
           DISPLAY "C-P".
       C-Q.
           PERFORM C-P.
       O-S SECTION.
           USE AFTER EXCEPTION OBJECT UREFOKK.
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
       END PROGRAM UREFOK.
       IDENTIFICATION DIVISION.
       CLASS-ID. UREFOKK.
       END CLASS UREFOKK.
