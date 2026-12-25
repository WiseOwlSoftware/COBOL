      *>--- conformance-case
      *> id: open-file-twice-in-exception-checking-perform
      *> rules: [SR-14.9.27.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb330-open-multi-file-imp1-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.3 SR3: "An OPEN statement that specifies
      *> file-name-1 more than once shall not be specified in
      *> imperative-statement-1 of an exception-checking PERFORM
      *> statement."
      *> The one file-name stands in both groups of the statement.
      *> Fails if the different files are counted, or the file-names of
      *> each group apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTWICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "optwic1.txt".
           SELECT F2 ASSIGN TO "optwic2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
<<             OPEN INPUT F1 OUTPUT F1
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           STOP RUN.
