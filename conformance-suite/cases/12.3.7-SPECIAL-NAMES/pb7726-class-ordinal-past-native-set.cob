      *>--- conformance-case
      *> id: pb7726-class-ordinal-past-native-set
      *> rules: [SR-12.3.7.3-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The ordinals of a CLASS THROUGH phrase expand to a run of
      *> native characters (§2002:12.2.6.3 GR12, §2014:12.3.6.3 GR12,
      *> §2023:12.3.7.4 GR12), and ordinal 65537 of UCS-4 is a
      *> character the native set of 16-bit code units does not hold.
      *> (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726DA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET U4 FOR NATIONAL IS UCS-4
           CLASS C9 FOR NATIONAL IS 65537 THRU 65538 IN U4.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
