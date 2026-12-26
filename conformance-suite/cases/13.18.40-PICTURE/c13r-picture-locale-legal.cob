      *>--- conformance-case
      *> id: c13r-picture-locale-legal
      *> rules: [2002-SR-13.16.38.2-29, 2014-SR-13.18.40.2-31,
      *>     SR-13.18.40.3-34, 2002-SR-13.16.38.2-30,
      *>     2014-SR-13.18.40.2-33, SR-13.18.40.3-36,
      *>     2014-SR-13.18.40.2-32, SR-13.18.40.3-35, 2002-SR-13.16.38.2-6,
      *>    SR-13.18.40.3-32, 2014-SR-13.18.40.2-29]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the format 2 PICTURE syntax rules
      *> whose violations are the flagged tests c13r-picture-locale-*:
      *> each of those is this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLOCL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9.99 LOCALE IS L SIZE IS 8.
       01  A2 PIC +9 LOCALE IS L SIZE IS 8.
       01  A3 PIC $9 LOCALE IS L SIZE IS 8.
       01  B1 PIC +9.99 LOCALE IS L SIZE IS 12.
       01  B2 PIC $9.9 LOCALE IS L SIZE IS 12.
       01  C1 PIC 9(31) LOCALE IS L SIZE IS 60.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
