      *>--- conformance-case
      *> id: perform-same-exception-and-file-repeated
      *> rules: [SR-14.9.28.3-15]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-same-exception-and-file-repeated-control
      *>---
      *> The leg of §2023:14.9.28.3 SR15: one exception-name twice,
      *> both times with the same file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pfxff.dat".
           SELECT G ASSIGN TO "pfxffg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               CONTINUE
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "A"
<<         WHEN EC-I-O-AT-END FILE F
               DISPLAY "B"
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
