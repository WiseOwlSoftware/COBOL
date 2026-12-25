      *>--- conformance-case
      *> id: inspect-converting-shorter-item
      *> rules: [1985-SR-VI.6.18.3-9]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-converting-shorter-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR9: the item of identifier-6 has
      *> two characters, literal-5 has three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V CONVERTING X2 TO "ABC".
           DISPLAY "DONE".
           STOP RUN.
