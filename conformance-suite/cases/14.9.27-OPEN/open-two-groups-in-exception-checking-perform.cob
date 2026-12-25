      *>--- conformance-case
      *> id: open-two-groups-in-exception-checking-perform
      *> rules: [SR-14.9.27.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb330-open-multi-file-imp1-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.3 SR3: "An OPEN statement that specifies
      *> file-name-1 more than once shall not be specified in
      *> imperative-statement-1 of an exception-checking PERFORM
      *> statement."
      *> The statement has two groups, INPUT and OUTPUT, and one
      *> file-name in each. Fails if the file-names of each group are
      *> counted apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPGRP2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "opgrp21.txt".
           SELECT F2 ASSIGN TO "opgrp22.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
<<             OPEN INPUT F1 OUTPUT F2
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
