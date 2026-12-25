      *>--- conformance-case
      *> id: g2023-currency-bare-space
      *> rules: [SR-12.3.7.3-22]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: g2023-currency-bare-space-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR22 - "It shall consist of a single character
      *> from the computer's compile-time coded character set that is
      *> neither the same as nor equivalent to any of the following":
      *> the space is named in b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURBARSPB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CURRENCY SIGN IS " ".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
