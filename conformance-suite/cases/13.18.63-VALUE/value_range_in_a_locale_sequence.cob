      *>--- conformance-case
      *> id: value_range_in_a_locale_sequence
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18, SR-13.18.63.3-27,
      *>    2014-SR-13.18.63.2-22, 2002-SR-13.16.61.2-19]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR26 b) and SR27 b) (§2002:13.16.61.2 SR18
      *> and SR19, §2014:13.18.63.2 SR21 and SR22) hold for a range of
      *> alphanumeric literals only when "the runtime collating
      *> sequence is known". "The runtime collating sequence is unknown
      *> when the collating sequence is defined by a locale or the
      *> collating sequence is otherwise determined at runtime." So the
      *> range "Z" THRU "A" is allowed IN an alphabet of a locale, and
      *> a FALSE value between the ends of the range is too.
      *> SET D1 TO FALSE stores B. A compiler that orders the literals
      *> by the native sequence refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "Q".
           88  D1 VALUE "A" THRU "C" IN LOC
               WHEN SET TO FALSE "B".
       01  X2 PIC X.
           88  D2 VALUE "Z" THRU "A" IN LOC.
       PROCEDURE DIVISION.
       MAIN-P.
           SET D1 TO FALSE.
           DISPLAY X1.
           STOP RUN.
