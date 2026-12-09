      *>--- conformance-case
      *> id: pb6714-length-as-computer-name-85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-IV.4.2.2.1-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - §1985:IV.4.2.2.1 SR2b: "The COBOL words LENGTH, RANDOM, and SUM may not be used as a
      *> system-name or as a user-defined word regardless of context". A computer-name is a system-name
      *> (§1985:VI.4.3.3 SR1), so SOURCE-COMPUTER. LENGTH. is refused (COBOL7654) citing SR2b, not the
      *> general reserved-word rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714LN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. LENGTH.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
