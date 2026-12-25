      *>--- conformance-case
      *> id: fd-format-indexed
      *> rules: [SR-13.4.5.3-5, 2014-SR-13.4.4.2-4,
      *>    2002-SR-13.3.4.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-format-indexed-control
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR5 (§2014:13.4.4.2 SR4, §2002:13.3.4.2 SR4):
      *> "Format 1 is the file description entry for a sequential
      *> file." Format 1 alone has the FORMAT clause. F is an indexed
      *> file. Its records are of variable length, which SR6 asks of
      *> the clause.
      *> Fails if only the LINAGE clause is held to the organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420ffi.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-KEY.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F FORMAT CHARACTER DATA RECORD VARYING FROM 4 TO 8.
       01  F-REC.
           05  F-KEY PIC X(3).
           05  F-N   PIC 9.
           05  F-T   PIC X OCCURS 0 TO 4 DEPENDING ON F-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
