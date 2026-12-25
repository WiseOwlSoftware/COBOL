      *>--- conformance-case
      *> id: picture-editing-letter-a-excluded
      *> rules: [SR-13.18.40.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-letter-a-excluded-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR8: "Character-1 shall be any basic letter in
      *> the COBOL character set except those specified in a
      *> CURRENCY-SIGN clause or a basic letter character A, B, C, D, E,
      *> N, P, R, S, V, X, Z or their lowercase equivalents."
      *> Character-1 is A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEXCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 99A99 EDITING A IS ":".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
