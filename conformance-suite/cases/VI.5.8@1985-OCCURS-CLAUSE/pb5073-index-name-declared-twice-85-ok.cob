      *>--- conformance-case
      *> id: pb5073-index-name-declared-twice-85-ok
      *> rules: [1985-SR-VI.5.8.3-14]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word
      *> within the program." The program without the violation; the
      *> control of pb5073-index-name-declared-twice-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
           05  ELU PIC X OCCURS 3 TIMES INDEXED BY IY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
