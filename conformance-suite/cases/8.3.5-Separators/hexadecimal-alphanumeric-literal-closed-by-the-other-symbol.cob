      *>--- conformance-case
      *> id: hexadecimal-alphanumeric-literal-closed-by-the-other-symbol
      *> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: literals_closed_by_their_own_symbol_control
      *> source-format: fixed
      *>---
      *> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: the
      *> closing delimiter is "a quotation mark when the opening
      *> delimiter uses a quotation mark". The opening delimiter is X" and
      *> the other symbol stands where the literal should end.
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
<<         MOVE X"41424344' TO HA
           MOVE NX'00410042' TO HN
           DISPLAY "END"
           STOP RUN.
