      *>--- conformance-case
      *> id: pb1154-validate-multi-in-f3
      *> rules: [SR-14.9.50.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: validate-in-exception-perform-refusal-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO 14.9.50.3 SR6: "A VALIDATE statement that specifies more
      *> than one identifier shall not be specified in an
      *> exception-checking PERFORM statement." The marked statement
      *> names two inside one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
<<             VALIDATE N M
           WHEN EXCEPTION INPUT
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "OK".
           STOP RUN.
