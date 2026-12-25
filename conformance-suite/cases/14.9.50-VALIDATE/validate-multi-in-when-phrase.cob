      *>--- conformance-case
      *> id: validate-multi-in-when-phrase
      *> rules: [SR-14.9.50.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: validate-multi-in-when-phrase-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO 14.9.50.3 SR6: "A VALIDATE statement that specifies more
      *> than one identifier shall not be specified in an
      *> exception-checking PERFORM statement." The marked statement
      *> names two in the WHEN phrase, a part of that statement too.
      *> Fails if only imperative-statement-1 of the PERFORM is
      *> searched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               VALIDATE N
           WHEN EXCEPTION INPUT
<<             VALIDATE N M
           END-PERFORM.
           DISPLAY "OK".
           STOP RUN.
