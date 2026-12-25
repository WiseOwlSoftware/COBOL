      *>--- conformance-case
      *> id: l1-perform-f3-sr14-file-repeat-cross-form-control
      *> rules: [SR-14.9.28.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1-perform-f3-sr14-file-repeat-cross-form:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PFN14B-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1pfn14b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               CONTINUE
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           DISPLAY "OK"
           STOP RUN.
