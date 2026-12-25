      *>--- conformance-case
      *> id: r85-symbolic-character-in-two-groups-control
      *> rules: [1985-SR-VI.4.5.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR7: "The same symbolic-character-1 must appear
      *> only once in a SYMBOLIC CHARACTERS clause." The control of
      *> r85-symbolic-character-in-two-groups: two names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610S1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A IS 66 SYM-B IS 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
