      *>--- conformance-case
      *> id: w85_1985-SR-VI_6_21_3-legal
      *> rules: [1985-SR-VI.6.21.3-2, 1985-SR-VI.6.21.3-4,
      *>    1985-SR-VI.6.21.3-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Rows 1985-SR-VI.6.21.3-2, -4 and -9 (THE PERFORM
      *>   STATEMENT): one program of the legal forms.
      *>   §1985:VI.6.21.3 SR2: "In format 4, if procedure-
      *>   name-1 is omitted, the AFTER phrase must not be
      *>   specified." (the in-line PERFORM VARYING has no
      *>   AFTER phrase; AFTER is written only with procedure-
      *>   name BUMP). §1985:VI.6.21.3 SR4: "Each identifier
      *>   represents a numeric elementary item described in
      *>   the Data Division. In format 2, identifier-1 must
      *>   be described as a numeric integer." (T, I and J are
      *>   numeric elementary items, and T in PERFORM T TIMES
      *>   is an integer). §1985:VI.6.21.3 SR9: "Literal in
      *>   the BY phrase must not be zero." (the BY literals
      *>   are 1 and 2).
      *> Derivation. INLINE: I runs 1 2 3 and S accumulates
      *>   1+2+3 = 6. NESTED: I takes 1 3 5 (the next 7
      *>   exceeds 5) and for each I, J takes 1 2, so BUMP
      *>   runs 3 x 2 = 6 times. TIMES: BUMP runs T = 3 times.
      *>   ZERO: the UNTIL condition I > 9 is false at I = 9
      *>   but the test is made before the first execution
      *>   (TEST BEFORE is the default), I = 9 is not greater
      *>   than 9, so the body runs once and I becomes 11: S =
      *>   1.
      *> How it can fail: a compiler that rejects a form or
      *>   runs the nested or timed loop a wrong number of
      *>   times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PERF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I      PIC 99 VALUE 0.
       01  J      PIC 9 VALUE 0.
       01  T      PIC 9 VALUE 3.
       01  S      PIC 99 VALUE 0.
       01  E-S    PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               ADD I TO S
           END-PERFORM.
           MOVE S TO E-S.
           DISPLAY "INLINE " E-S.
           MOVE 0 TO S.
           PERFORM BUMP VARYING I FROM 1 BY 2 UNTIL I > 5
                   AFTER J FROM 1 BY 1 UNTIL J > 2.
           MOVE S TO E-S.
           DISPLAY "NESTED " E-S.
           MOVE 0 TO S.
           PERFORM BUMP T TIMES.
           MOVE S TO E-S.
           DISPLAY "TIMES " E-S.
           MOVE 0 TO S.
           PERFORM VARYING I FROM 9 BY 2 UNTIL I > 9
               ADD 1 TO S
           END-PERFORM.
           MOVE S TO E-S.
           DISPLAY "ZERO " E-S.
           STOP RUN.
       BUMP.
           ADD 1 TO S.
