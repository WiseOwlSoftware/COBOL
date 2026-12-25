      *>--- conformance-case
      *> id: l1-perform-f3-sr14-file-repeat-same-phrase-control
      *> rules: [SR-14.9.28.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of l1-perform-f3-sr14-file-repeat-same-phrase: the
      *> same program with two file-names that differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN14C-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn14c.txt".
           SELECT F2 ASSIGN TO "l1pfn14d.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EXCEPTION F1 F2
               CONTINUE
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
