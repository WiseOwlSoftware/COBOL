      *>--- conformance-case
      *> id: pb5577-validate-varying-no-occurs
      *> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1,
      *>    2002-SR-13.16.62.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-validate-varying-no-occurs-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR1: "The entry containing the VARYING clause
      *> shall also contain an OCCURS clause or, if the VARYING clause
      *> appears in a report group description entry, a multiple LINE or
      *> multiple COLUMN clause."
      *> The entry of B in the working-storage section has a VARYING
      *> clause and no OCCURS clause. Its control
      *> pb5577-validate-varying-no-occurs-control is the same program
      *> with OCCURS 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A     PIC 9 OCCURS 3.
<<         05  B     PIC 9 VARYING I.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "1234" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
