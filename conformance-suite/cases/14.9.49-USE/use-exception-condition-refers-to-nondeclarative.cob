      *>--- conformance-case
      *> id: use-exception-condition-refers-to-nondeclarative
      *> rules: [SR-14.9.49.3-3, 2014-SR-14.9.45.2-3,
      *>    2002-SR-14.8.45.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-references-each-format-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR3, ALL FORMATS: "Within a declarative
      *> procedure, there shall be no reference to any nondeclarative
      *> procedures except in a RESUME statement." (§2014:14.9.45.2 SR3,
      *> §2002:14.8.45.2 SR3.)
      *> The procedure of USE AFTER EXCEPTION
      *> CONDITION goes to M-END, a nondeclarative procedure.
      *> A compiler that checks only the declaratives of files accepts
      *> the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UREF33.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS UREF33K.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "UREF33.TXT".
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
<<         GO TO M-END.
       O-S SECTION.
           USE AFTER EXCEPTION OBJECT UREF33K.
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
       END PROGRAM UREF33.
       IDENTIFICATION DIVISION.
       CLASS-ID. UREF33K.
       END CLASS UREF33K.
