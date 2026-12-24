      *>--- conformance-case
      *> id: r85-asterisk-with-blank-when-zero
      *> rules: [1985-SR-VI.5.9.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.3 SR7: "The asterisk when used as the zero
      *> suppression symbol and the clause BLANK WHEN ZERO may not
      *> appear in the same entry."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85AB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC ***9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
