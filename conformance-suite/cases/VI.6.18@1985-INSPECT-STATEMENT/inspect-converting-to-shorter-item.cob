      *>--- conformance-case
      *> id: inspect-converting-to-shorter-item
      *> rules: [1985-SR-VI.6.18.3-9]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-converting-to-shorter-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR9: literal-4 has three
      *> characters, the item of identifier-7 has two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V CONVERTING "ABC" TO X2.
           DISPLAY "DONE".
           STOP RUN.
