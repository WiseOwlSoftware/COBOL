      *>--- conformance-case
      *> id: perform-inline-times-noninteger-identifier
      *> rules: [2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2,
      *>    SR-14.9.28.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform-inline-times-noninteger-identifier-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR2 stands under FORMATS 1 AND 2:
      *> "Identifier-1 shall be an integer." The PERFORM statement is
      *> an inline one and F has a digit after the point.
      *> Fails if the count is checked for the out-of-line format only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFITN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9V9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM F TIMES
               DISPLAY "P"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
