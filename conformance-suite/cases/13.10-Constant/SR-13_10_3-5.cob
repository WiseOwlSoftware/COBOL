      *>--- conformance-case
      *> id: SR-13_10_3-5
      *> rules: [SR-13.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR5: no literal of arithmetic-expression-1 shall
      *> depend on the constant's own value. C-NEXT is made of C-BASE,
      *> and C-TOP of C-NEXT, each another constant: 5 + 3 = 8 and 8 * 2
      *> = 16. pb1231-constant-direct-cycle and
      *> pb1231-constant-indirect-cycle have the two refusals.
      *> Fails if an expression made of other constants is refused, or
      *> has another value: 5 + 3 * 2, written as text, is 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-BASE CONSTANT AS 5.
       01  C-NEXT CONSTANT AS C-BASE + 3.
       01  C-TOP  CONSTANT AS C-NEXT * 2.
       01  W-NUM  PIC Z9.
       PROCEDURE DIVISION.
           MOVE C-NEXT TO W-NUM
           DISPLAY W-NUM
           MOVE C-TOP TO W-NUM
           DISPLAY W-NUM
           STOP RUN.
