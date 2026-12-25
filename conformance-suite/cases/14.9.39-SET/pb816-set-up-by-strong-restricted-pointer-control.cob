      *>--- conformance-case
      *> id: pb816-set-up-by-strong-restricted-pointer-control
      *> rules: [SR-14.9.39.3-24, 2014-SR-14.9.35.2-24,
      *>    2002-SR-14.8.35.2-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb816-set-up-by-strong-restricted-pointer:
      *> identifier-9 is restricted to a type that is not described with
      *> the STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB816N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 R-A PIC X(4).
       01 PTR-T IS TYPEDEF USAGE POINTER TO REC-T.
       01 REC-W IS TYPEDEF.
          05 W-A PIC X(4).
       01 PTR-W IS TYPEDEF USAGE POINTER TO REC-W.
       01 P1 TYPE PTR-T.
       01 PW TYPE PTR-W.
       01 HOLDER TYPE REC-T.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P1 TO ADDRESS OF HOLDER
           SET PW UP BY 4
           DISPLAY "DONE"
           STOP RUN.
