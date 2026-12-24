      *>--- conformance-case
      *> id: r85-alphabet-through-literal-of-two-characters
      *> rules: [1985-SR-VI.4.5.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR4: "b. If nonnumeric and associated with a
      *> THROUGH or ALSO phrase, must each be one character in length."
      *> The first literal of the THROUGH phrase holds two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "AB" THRU "C".
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
