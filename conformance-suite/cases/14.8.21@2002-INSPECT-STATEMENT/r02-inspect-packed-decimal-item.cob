      *>--- conformance-case
      *> id: r02-inspect-packed-decimal-item
      *> rules: [2002-SR-14.8.21.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR1: "Identifier-1 shall reference either an
      *> alphanumeric or national group item or an elementary item
      *> described implicitly or explicitly as usage display or
      *> national."
      *> V is an elementary item of another usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC 9(4) USAGE PACKED-DECIMAL.
       01  C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       M.
           INSPECT V TALLYING C FOR CHARACTERS.
           STOP RUN.
