      *>--- conformance-case
      *> id: add-1985-format-3-receiver-not-a-group-ok
      *> rules: [1985-SR-VI.6.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-format-3-receiver-not-a-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADD857-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 1.
       01 M PIC 9(3) VALUE 2.
       01 R PIC 9(4) VALUE 0.
       01 E PIC ZZ9.
       01 X PIC X(4) VALUE "0000".
       01 G.
          05 A PIC 9(3) VALUE 1.
       01 H.
          05 A PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING G TO H
           DISPLAY "DONE"
           STOP RUN.
