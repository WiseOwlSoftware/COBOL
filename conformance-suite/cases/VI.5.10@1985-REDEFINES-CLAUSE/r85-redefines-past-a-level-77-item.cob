      *>--- conformance-case
      *> id: r85-redefines-past-a-level-77-item
      *> rules: [1985-SR-VI.5.10.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR11: "The entries giving the new descriptions
      *> of the character positions must follow the entries defining
      *> the area of data-name-2, without intervening entries that
      *> define new character positions."
      *> C defines new character positions between A and B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC X(2).
       77  C PIC X.
       77  B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
