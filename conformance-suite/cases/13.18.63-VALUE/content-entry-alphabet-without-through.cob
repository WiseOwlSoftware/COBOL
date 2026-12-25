      *>--- conformance-case
      *> id: content-entry-alphabet-without-through
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-alphabet-without-through-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR31 (§2002:13.16.61.2 SR23, §2014:13.18.63.2
      *> SR26), under the heading FORMATS 3 AND 5 of 2002:
      *> "Alphabet-name-1 may be specified only when the literals
      *> specified in the THROUGH phrase are of class alphanumeric or
      *> national."
      *> The marked entry is a content-validation entry with no THROUGH
      *> phrase, so alphabet-name-1 may not be written. A compiler that
      *> looks at the alphabet of such an entry only when a range is
      *> written accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNTNOTHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V2 PIC X.
<<         88  VALUES "A" IN AA VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
