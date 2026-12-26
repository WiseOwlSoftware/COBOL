      *>--- conformance-case
      *> id: alphabet-ordinal-beyond-native-in-a-later-entry-control
      *> rules: [1985-SR-VI.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> alphabet-ordinal-beyond-native-in-a-later-entry: the
      *> ordinals 1 and 2 are in each native character set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133ALPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "X", 1 ALSO 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
