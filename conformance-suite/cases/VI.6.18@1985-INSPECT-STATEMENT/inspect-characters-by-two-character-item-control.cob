      *>--- conformance-case
      *> id: inspect-characters-by-two-character-item-control
      *> rules: [1985-SR-VI.6.18.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-characters-by-two-character-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ8-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V REPLACING CHARACTERS BY X1.
           DISPLAY "DONE".
           STOP RUN.
