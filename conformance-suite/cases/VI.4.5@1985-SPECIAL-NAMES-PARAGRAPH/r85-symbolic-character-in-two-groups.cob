      *>--- conformance-case
      *> id: r85-symbolic-character-in-two-groups
      *> rules: [1985-SR-VI.4.5.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-character-in-two-groups-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR7: "The same symbolic-character-1 must appear
      *> only once in a SYMBOLIC CHARACTERS clause." SYM-A appears in
      *> two groups of names and integers of one clause;
      *> 1985-SR-VI_4_5_3-7 has it twice in one group. A compiler that
      *> compares the names of one group only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610S1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A IS 66 SYM-A IS 67.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
