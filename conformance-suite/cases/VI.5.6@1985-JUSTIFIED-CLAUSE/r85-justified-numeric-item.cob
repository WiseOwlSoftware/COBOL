      *>--- conformance-case
      *> id: r85-justified-numeric-item
      *> rules: [1985-SR-VI.5.6.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be specified
      *> for any data item described as numeric or for which editing is
      *> specified."
      *> J is a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85JN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J PIC 9(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
