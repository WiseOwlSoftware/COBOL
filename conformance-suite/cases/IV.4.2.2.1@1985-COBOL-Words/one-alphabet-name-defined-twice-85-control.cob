      *>--- conformance-case
      *> id: one-alphabet-name-defined-twice-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> one-alphabet-name-defined-twice-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTWOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ONE-NAME IS NATIVE
           ALPHABET OTHER-NAME IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
