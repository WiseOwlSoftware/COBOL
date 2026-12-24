      *>--- conformance-case
      *> id: pb8340-pop-of-source-below-2023
      *> rules: [GR-7.3.20.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The POP directive (§2023:7.3.20) is new in COBOL-2023, so an
      *> older edition refuses each of these lines as a directive it does not
      *> have, COBOL0900, in a false path and outside one, and the rule
      *> of an unsuccessful POP (§2023:7.3.20.4 GR2) is not asked there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8340D.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF 1 = 2
       >>POP SOURCE
       >>END-IF
       >>POP SOURCE
           DISPLAY "OK".
           STOP RUN.
