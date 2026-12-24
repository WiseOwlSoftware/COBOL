      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-3-2
      *> rules: [2002-SR-12.2.5.2-3, 2014-SR-12.3.5.2-3]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR3: "Locale-name-1 and locale-name-2 shall be
      *> locale names defined in the SPECIAL-NAMES paragraph." The
      *> program has no SPECIAL-NAMES paragraph, so NOLOC is defined
      *> nowhere and the clause that names it is illegal, whatever
      *> locales an implementation has.
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. CHARACTER CLASSIFICATION IS NOLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY X
           STOP RUN.
