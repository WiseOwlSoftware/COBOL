      *>--- conformance-case
      *> id: validate-in-exception-perform-refusal-control
      *> rules: [SR-14.9.50.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The legal twin of a VALIDATE statement that names two
      *> identifiers inside an exception-checking PERFORM statement
      *> (ISO 14.9.50.3 SR6): it names one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4VALEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
<<             VALIDATE N
           WHEN EXCEPTION INPUT
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "OK".
           STOP RUN.
