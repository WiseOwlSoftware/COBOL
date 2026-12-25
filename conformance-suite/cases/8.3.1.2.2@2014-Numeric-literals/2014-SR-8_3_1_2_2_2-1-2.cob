      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_2_2-1-2
      *> rules: [2014-SR-8.3.1.2.2.2-1, SR-8.3.3.3.3-1,
      *>    2002-SR-8.3.1.2.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating-literal-with-a-space-control
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.2.2 SR1 (§2002:8.3.1.2.2.2 SR1, §2023:8.3.3.3.3
      *> SR1): "A floating-point numeric literal is formed from two
      *> fixed-point numeric literals separated by the letter 'E' without
      *> intervening spaces." On the marked line a space stands between
      *> the letter and the second literal.
      *> Fails if spaces after the letter are skipped (150).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE 1.5E 2 TO N.
           IF N = 150 DISPLAY "150" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
