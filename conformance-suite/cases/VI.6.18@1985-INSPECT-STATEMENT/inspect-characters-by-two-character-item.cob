      *>--- conformance-case
      *> id: inspect-characters-by-two-character-item
      *> rules: [1985-SR-VI.6.18.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-characters-by-two-character-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR8: the item of identifier-5 has
      *> two characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V REPLACING CHARACTERS BY X2.
           DISPLAY "DONE".
           STOP RUN.
