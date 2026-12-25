      *>--- conformance-case
      *> id: sd-without-a-file-control-entry
      *> rules: [2002-SR-13.3.5.2-1, 2014-SR-13.4.5.2-1, SR-13.4.6.3-1,
      *>    SR-9.1.19-p2, 2014-SR-9.1.16-p2, 2002-SR-9.1.16-p2,
      *>    SR-9.1.20-p2, 2014-SR-9.1.17-p2, 2002-SR-9.1.17-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sd-without-a-file-control-entry-ok
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.3 SR1 (§2002:13.3.5.2 SR1): file-name-1 of a sort-merge
      *> file description entry shall be specified in a file control entry.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDNOSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sdnosel.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     SD  S9.
       01  S9-REC PIC X(4).
       FD  F.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
