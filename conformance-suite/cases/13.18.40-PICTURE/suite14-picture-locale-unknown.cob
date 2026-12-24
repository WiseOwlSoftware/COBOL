      *>--- conformance-case
      *> id: suite14-picture-locale-unknown
      *> rules: [SR-13.18.40.3-37, 2014-SR-13.18.40.2-34,
      *>    2002-SR-13.16.38.2-31]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_picture_locale_declared
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR34: "Locale-name-1 shall be specified in
      *> the LOCALE clause in the SPECIAL-NAMES paragraph."
      *> The LOCALE clause specifies LOC-1; the PICTURE clause names
      *> LOC-2, which nothing specifies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  L PIC $9(4).99 LOCALE IS LOC-2 SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH(L) = 20
               DISPLAY "20 POSITIONS"
           ELSE
               DISPLAY "?"
           END-IF
           STOP RUN.
