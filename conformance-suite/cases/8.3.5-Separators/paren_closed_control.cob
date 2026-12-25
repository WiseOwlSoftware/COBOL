      *>--- conformance-case
      *> id: paren_closed_control
      *> rules: [SR-8.3.5-4, 2014-SR-8.3.2-4, GR-8.8.1.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of l1c17-paren-unclosed: the left parenthesis has
      *> its right parenthesis, 4 + 1 = 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1).
           MOVE N-A TO E.
           DISPLAY "N=" E.
           STOP RUN.
