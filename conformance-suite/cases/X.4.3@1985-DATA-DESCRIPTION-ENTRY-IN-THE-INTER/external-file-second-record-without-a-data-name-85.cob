      *>--- conformance-case
      *> id: external-file-second-record-without-a-data-name-85
      *> rules: [1985-SR-X.4.3.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    external-file-second-record-without-a-data-name-85-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.3.3 SR5: "Data-name-1 must be specified for any entry
      *> containing the GLOBAL or EXTERNAL clause, or for record
      *> descriptions associated with a file description entry which
      *> contains the EXTERNAL or GLOBAL clause." The first record
      *> description of the external file has a data-name, the second
      *> has none. A compiler that checks the first one alone accepts
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609XRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m609xrf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F1-REC PIC X(10).
<<     01  FILLER PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
