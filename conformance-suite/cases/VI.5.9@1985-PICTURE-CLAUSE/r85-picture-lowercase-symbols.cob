      *>--- conformance-case
      *> id: r85-picture-lowercase-symbols
      *> rules: [1985-SR-VI.5.9.3-3, 1985-GR-VI.5.9.5-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.3 SR3: "The lowercase letters corresponding to
      *> the uppercase letters representing the PICTURE symbols A, B,
      *> P, S, V, X, Z, CR, and DB are equivalent to their uppercase
      *> representations in a PICTURE character-string."
      *> Each of the nine is written in lowercase, and each item gives
      *> what its uppercase string gives: aab of "KL" the two letters
      *> and a space; xx "M7"; zz9 of 5 two spaces and 5; s9v9 holds
      *> -2.5, which 9.9cr shows as 2.5CR ("the uppercase letters are
      *> the insertion characters", §1985:VI.5.9.5 GR6) and 9.9db as
      *> 2.5DB; 9pp holds 300.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LOWR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC aab.
       01  E2 PIC xx.
       01  E3 PIC zz9.
       01  N4 PIC s9v9.
       01  E4 PIC 9.9cr.
       01  E5 PIC 9.9db.
       01  N6 PIC 9pp.
       01  E6 PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE "KL" TO E1.
           MOVE "M7" TO E2.
           MOVE 5 TO E3.
           MOVE -2.5 TO N4.
           MOVE N4 TO E4.
           MOVE N4 TO E5.
           MOVE 300 TO N6.
           MOVE N6 TO E6.
           DISPLAY "[" E1 "][" E2 "][" E3 "]".
           DISPLAY "[" E4 "][" E5 "][" E6 "]".
           STOP RUN.
