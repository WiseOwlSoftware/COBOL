      *>--- conformance-case
      *> id: end-program-name-of-a-later-program-control
      *> rules: [SR-10.7.3-2, 2014-SR-10.7.2-2, 2002-SR-10.6.2-2,
      *>    1985-SR-VI.2.4.3-2, 1985-SR-X.2.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:10.7.3 SR2 (§2014:10.7.2 SR2 and §2002:10.6.2 SR2 the
      *> same): "Program-name-1 shall be identical to the program-name
      *> declared in a preceding PROGRAM-ID paragraph." §1985:VI.2.4.3
      *> SR2 and §1985:X.2.5.3 SR2: "a program-name declared in a
      *> preceding PROGRAM-ID paragraph". The control of
      *> end-program-name-of-a-later-program: the end marker of the
      *> first program names that program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDLATK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST".
           STOP RUN.
       END PROGRAM ENDLATK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDLATC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND".
       END PROGRAM ENDLATC.
