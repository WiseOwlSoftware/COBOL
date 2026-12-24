      *>--- conformance-case
      *> id: r85-inspect-converting-before-twice
      *> rules: [1985-SR-VI.6.18.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR4: "No more than one BEFORE phrase and one
      *> AFTER phrase can be specified for any one ALL, LEADING,
      *> CHARACTERS, FIRST, or CONVERTING phrase."
      *> The CONVERTING phrase has two BEFORE phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C44.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "AABCDE".
       PROCEDURE DIVISION.
       M.
           INSPECT X CONVERTING "ABC" TO "XYZ"
               BEFORE "E" BEFORE "C".
           STOP RUN.
