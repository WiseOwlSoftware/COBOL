      *>--- conformance-case
      *> id: assign-second-literal-numeric
      *> rules: [SR-12.4.5.2-4, 2014-SR-12.4.4.2-4,
      *>    2002-SR-12.3.4.2-4, 1985-SR-VII.2.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g85-assign-to-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR4 (§2014:12.4.4.2 SR4, §2002:12.3.4.2 SR4):
      *> "Literal-1 shall be an alphanumeric literal". The format
      *> repeats literal-1. The first literal is alphanumeric, the
      *> second is the numeric literal 5. Whether a second literal is
      *> allowed at all is the implementor's (§2023:12.4.5.2 SR5), so
      *> the control has one; a numeric one is allowed by none. Fails
      *> if the operands after the first are passed over.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28ASN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F1 ASSIGN TO "m28asn.dat" 5.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
