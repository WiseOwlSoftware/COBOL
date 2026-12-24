      *>--- conformance-case
      *> id: r85-alphabet-ordinal-zero
      *> rules: [1985-SR-VI.4.5.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR4: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set."
      *> The literal 0 is below the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS 0 THRU 5.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
