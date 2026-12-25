      *>--- conformance-case
      *> id: content_range_in_a_locale_sequence
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> accept: {from: 2002}
      *> requires: [A.4.9, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR38 b) (§2002:13.16.61.2 SR28,
      *> §2014:13.18.63.2 SR31) asks that literal-5 be less than
      *> literal-6 only when "the runtime collating sequence is known".
      *> "The runtime collating sequence is unknown when the collating
      *> sequence is defined by a locale or the collating sequence is
      *> otherwise determined at runtime." So the range "Z" THRU "A" is
      *> allowed IN an alphabet of a locale. A compiler that orders the
      *> literals by the native sequence refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X.
           88  VALUES "Z" THRU "A" IN LOC VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
