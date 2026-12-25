      *>--- conformance-case
      *> id: r85-external-in-file-section-record
      *> rules: [1985-SR-X.4.5.3-1, 1985-SR-X.4.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-external-in-file-section-record-control
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.3 SR1: "The EXTERNAL clause may be specified only
      *> in file description entries (see pages X-15 through X-18) or
      *> in record description entries in the Working-Storage Section
      *> (see pages X-19 through X-21)." The clause stands in a record
      *> description entry of the File Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XDF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85XDF1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
<<     01  F1-REC EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
