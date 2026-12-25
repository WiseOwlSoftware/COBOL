      *>--- conformance-case
      *> id: use-reporting-entered-by-go-to
      *> rules: [SR-14.9.49.3-4, 2014-SR-14.9.45.2-4,
      *>    2002-SR-14.8.45.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-references-each-format-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR4, ALL FORMATS: "Procedure-names within a
      *> declarative section may be referenced in a different declarative
      *> section or in a nondeclarative procedure only with a PERFORM
      *> statement." (§2014:14.9.45.2 SR4, §2002:14.8.45.2 SR4.)
      *> A nondeclarative procedure goes to R-P in the section of USE
      *> BEFORE REPORTING.
      *> A compiler that checks only the declaratives of files accepts
      *> the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UREF42.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS UREF42K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UREF42.TXT".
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
           USE AFTER EXCEPTION OBJECT UREF42K.
       O-P.
           DISPLAY "O-P".
       O-Q.
           PERFORM O-P.
       O-R.
           PERFORM C-P.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
<<         GO TO R-P.
       M-2.
           PERFORM C-P.
       M-3.
           PERFORM O-P.
       M-4.
           STOP RUN.
       M-END.
           CONTINUE.
       END PROGRAM UREF42.
       IDENTIFICATION DIVISION.
       CLASS-ID. UREF42K.
       END CLASS UREF42K.
