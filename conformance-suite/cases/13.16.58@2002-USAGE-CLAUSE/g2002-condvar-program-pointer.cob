      *>--- conformance-case
      *> id: g2002-condvar-program-pointer
      *> rules: [2002-SR-13.16.58.2-10, 2014-SR-13.18.60.2-11,
      *>    SR-13.18.60.3-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-condvar-program-pointer-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class
      *> index, object, or pointer shall not be a conditional
      *> variable." §2014:13.18.60.2 SR11 and §2023:13.18.60.3 SR11 say
      *> the same of class pointer.
      *> A program-pointer is of class pointer, so the level 88 entry
      *> under PP makes it a conditional variable. Fails if the
      *> compiler looks for USAGE POINTER and not for the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
<<         88 PP-X VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
