      *>--- conformance-case
      *> id: perform-same-exception-and-file-repeated-control
      *> rules: [SR-14.9.28.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> perform-same-exception-and-file-repeated:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXFF-C.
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
           WHEN EC-I-O-AT-END FILE G
               DISPLAY "B"
           END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
