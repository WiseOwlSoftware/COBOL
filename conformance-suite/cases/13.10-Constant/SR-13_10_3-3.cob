      *>--- conformance-case
      *> id: SR-13_10_3-3
      *> rules: [SR-13.10.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR3: "All subscripts of data-name-1 and
      *> data-name-2 shall be literals." E(2) is an occurrence of 7
      *> characters and H(1, 2) one of 4.
      *> Fails if a literal subscript is refused or left out of account:
      *> the whole table E has 21 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(7) OCCURS 3 TIMES.
          05 G OCCURS 2 TIMES.
             10 H PIC X(4) OCCURS 2 TIMES.
       01 C-LEN CONSTANT AS LENGTH OF E(2).
       01 D-LEN CONSTANT AS LENGTH OF H(1, 2).
       01 W-OUT PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-LEN TO W-OUT
           DISPLAY W-OUT
           MOVE D-LEN TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
