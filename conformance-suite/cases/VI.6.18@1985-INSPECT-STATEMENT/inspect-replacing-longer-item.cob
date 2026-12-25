      *>--- conformance-case
      *> id: inspect-replacing-longer-item
      *> rules: [1985-SR-VI.6.18.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-replacing-longer-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR7: the item of identifier-3 has
      *> two characters, literal-3 has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V REPLACING ALL X2 BY "A".
           DISPLAY "DONE".
           STOP RUN.
