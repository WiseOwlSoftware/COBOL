      *>--- conformance-case
      *> id: alphabet-ordinal-beyond-native-in-a-later-entry
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    alphabet-ordinal-beyond-native-in-a-later-entry-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "The literals specified in the literal
      *> phrase of the ALPHABET clause: a. If numeric, must be
      *> unsigned integers and must have a value within the range of
      *> one through the maximum number of characters in the native
      *> character set." The literal phrase has two entries, and the
      *> fault is in the second: no character set has 2000000
      *> characters. The control writes 2. Fails if the literals of
      *> the first entry only are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133ALPF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "X", 1 ALSO 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
