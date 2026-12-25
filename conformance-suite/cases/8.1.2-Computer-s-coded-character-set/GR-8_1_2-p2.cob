      *>--- conformance-case
      *> id: GR-8_1_2-p2
      *> rules: [GR-8.1.2-p2, GR-8.1.2-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2: a literal may contain any characters of the
      *> source coded character set the implementor allows; WiseOwl
      *> allows all of these, so they are held unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCHARS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(14) VALUE "@#!?~[]{}%^\|`".
       01 W2 PIC X(3) VALUE "aéz".
       01 W3 PIC N(3) VALUE N"aéz".
       01 W4 PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY W1
           IF W1 = "@#!?~[]{}%^\|`" DISPLAY "EQ1" ELSE DISPLAY "NE1"
           END-IF
           DISPLAY W2
           MOVE FUNCTION DISPLAY-OF(W3) TO W4
           DISPLAY W4
           STOP RUN.
