      *>--- conformance-case
      *> id: inspect-replacing-by-longer-item
      *> rules: [1985-SR-VI.6.18.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-replacing-by-longer-item-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR7: literal-1 has one character,
      *> the item of identifier-5 has two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V REPLACING ALL "A" BY X2.
           DISPLAY "DONE".
           STOP RUN.
