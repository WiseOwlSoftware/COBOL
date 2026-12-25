      *>--- conformance-case
      *> id: floating-literal-with-a-space
      *> rules: [SR-8.3.3.3.3-1, 2014-SR-8.3.1.2.2.2-1,
      *>    2002-SR-8.3.1.2.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating-literal-with-a-space-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.3.3 SR1: "A floating-point numeric literal is
      *> formed from two fixed-point numeric literals separated by the
      *> letter 'E' without intervening spaces." A space stands between
      *> the first literal and the letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE 1.5 E2 TO N.
           IF N = 150 DISPLAY "150" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
