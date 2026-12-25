      *>--- conformance-case
      *> id: alphabet_of_an_undefined_locale_name-control
      *> rules: [2002-SR-12.2.6.2-21]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of alphabet_of_an_undefined_locale_name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPNOLOCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS LOCALE NOWHERE
           LOCALE NOWHERE IS SUITE-LOCALE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A"
           STOP RUN.
