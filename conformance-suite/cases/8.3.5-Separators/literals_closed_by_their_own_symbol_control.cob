      *>--- conformance-case
      *> id: literals_closed_by_their_own_symbol_control
      *> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5. The
      *> control of the four tests of a literal that is closed by the
      *> other symbol: each literal is closed by its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSOTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO PIC 1(8).
       01 HA PIC X(4).
       01 HN PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"01100110" TO BO
           MOVE BX'66' TO BO
           MOVE X"41424344" TO HA
           MOVE NX'00410042' TO HN
           DISPLAY "END"
           STOP RUN.
