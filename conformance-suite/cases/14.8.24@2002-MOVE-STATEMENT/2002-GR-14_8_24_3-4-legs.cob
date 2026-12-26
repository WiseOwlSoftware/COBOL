      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-4-legs
      *> rules: [2002-GR-14.8.24.3-4, 2014-GR-14.9.24.3-6,
      *>    GR-14.9.25.4-6, 2002-GR-13.16.38.3-13, GR-13.18.40.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR4, the legs the other cases of the rule leave
      *> unshown:
      *> a) a sender with picture symbol P: the digit positions written with
      *>    it are zero and are counted in the size, so 99PP holding 1200
      *>    moved to X(5) is "1200 ".
      *> a) a sender of class boolean moves its boolean value: B"101" to X(5)
      *>    is "101  ".
      *> b) a numeric-edited sender is de-edited: $1,234.50 to 9(4)V99,
      *>    shown through 9999.99, is 1234.50.
      *> c) an alphabetic receiver is left-justified and space-filled
      *>    (§2002:14.5.8 rule 5): "AB" to A(4) is "AB  ".
      *> d) a boolean receiver is aligned at its leftmost boolean position
      *>    with zero fill (§2002:14.5.8 rule 6): B"10" to 1(4) is 1000,
      *>    shown through X(5).
      *> Each leg fails with a different line if its conversion is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6MOVEGR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NP   PIC 99PP VALUE 1200.
       01 X5   PIC X(5).
       01 BS   PIC 1(3) VALUE B"101".
       01 ED   PIC $Z,ZZ9.99.
       01 NV   PIC 9(4)V99.
       01 NVE  PIC 9999.99.
       01 AL   PIC A(4).
       01 BR   PIC 1(4).
       PROCEDURE DIVISION.
           MOVE NP TO X5
           DISPLAY "[" X5 "]"
           MOVE BS TO X5
           DISPLAY "[" X5 "]"
           MOVE 1234.5 TO ED
           MOVE ED TO NV
           MOVE NV TO NVE
           DISPLAY "[" ED "] " NVE
           MOVE "AB" TO AL
           DISPLAY "[" AL "]"
           MOVE B"10" TO BR
           MOVE BR TO X5
           DISPLAY "[" X5 "]"
           STOP RUN.
