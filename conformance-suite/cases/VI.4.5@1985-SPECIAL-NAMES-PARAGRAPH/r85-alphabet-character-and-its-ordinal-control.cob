      *>--- conformance-case
      *> id: r85-alphabet-character-and-its-ordinal-control
      *> rules: [1985-SR-VI.4.5.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-alphabet-character-and-its-ordinal: the
      *> ordinal positions are those of B in ASCII and in EBCDIC, so no
      *> character is specified twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AO2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "A", 67, 195.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
