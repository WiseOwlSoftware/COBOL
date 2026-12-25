      *>--- conformance-case
      *> id: suite14_picture_locale_declared
      *> rules: [SR-13.18.40.3-37, 2014-SR-13.18.40.2-34,
      *>    2002-SR-13.16.38.2-31, 2014-FMT-13.18.40.1,
      *>    2002-FMT-13.16.38.1, FMT-13.18.40.2, GR-13.18.40.4-17,
      *>    2002-GR-13.16.38.3-16, 2014-GR-13.18.40.3-16]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR34: "Locale-name-1 shall be specified in
      *> the LOCALE clause in the SPECIAL-NAMES paragraph."
      *> The legal side: LOC-1 is defined there and named in the
      *> PICTURE clause of L. Nothing is edited, because the locale and
      *> the text it gives are the implementor's; the size of the item
      *> is integer-1.
      *> The control of suite14-picture-locale-unknown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC $9(4).99 LOCALE IS LOC-1 SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH(L) = 20
               DISPLAY "20 POSITIONS"
           ELSE
               DISPLAY "?"
           END-IF
           STOP RUN.
