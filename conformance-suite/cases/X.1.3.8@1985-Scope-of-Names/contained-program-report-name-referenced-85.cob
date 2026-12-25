      *>--- conformance-case
      *> id: contained-program-report-name-referenced-85
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: contained-program-report-name-referenced-85-control
      *>---
      *> §1985:X.1.3.8.2 p3: "A program cannot reference any
      *> condition-name, data-name, file-name, record-name, or
      *> report-name declared in any program it contains." The name is a
      *> global one, so that only the direction of the reference forbids
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTRPT.
       PROCEDURE DIVISION.
       P-1.
           CALL "XIN".
<<         INITIATE RP1.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "xin85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1 GLOBAL REPORT IS RP1.
       REPORT SECTION.
       RD RP1 GLOBAL PAGE LIMIT IS 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       I-1.
           OPEN OUTPUT F1.
       I-2.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM OUTRPT.
