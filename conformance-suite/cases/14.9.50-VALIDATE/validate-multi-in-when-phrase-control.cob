      *>--- conformance-case
      *> id: validate-multi-in-when-phrase-control
      *> rules: [SR-14.9.50.3-6]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validate-multi-in-when-phrase: the VALIDATE
      *> statement in the WHEN phrase names one identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMWHC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               VALIDATE N
           WHEN EXCEPTION INPUT
<<             VALIDATE N
           END-PERFORM.
           DISPLAY "OK".
           STOP RUN.
