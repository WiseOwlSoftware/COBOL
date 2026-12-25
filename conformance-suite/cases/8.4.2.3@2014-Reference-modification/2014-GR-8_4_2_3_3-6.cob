      *>--- conformance-case
      *> id: 2014-GR-8_4_2_3_3-6
      *> rules: [2014-GR-8.4.2.3.3-6, 2002-GR-8.4.2.3.3-6,
      *>    GR-8.4.3.3.4-6, 2002-GR-8.4.2.3.3-2, 2014-GR-8.4.2.3.3-2,
      *>    GR-8.4.3.3.4-2, 2002-GR-8.4.2.3.3-3, 2014-GR-8.4.2.3.3-3,
      *>    GR-8.4.3.3.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.3.3 GR6: "The unique data item is considered to be
      *> an elementary data item without the JUSTIFIED clause", and has
      *> the class, category and usage of identifier-1 except that a)
      *> alphanumeric-edited is alphanumeric, b) national-edited is
      *> national, c) numeric and numeric-edited are national with
      *> usage national and alphanumeric otherwise, and d) an
      *> alphanumeric group item has usage display.
      *> J: MOVE puts A at the left. A, B, C and E: what is moved is
      *> not edited. N and D: 005 as characters is not 5 followed by
      *> spaces, where the numbers would be equal. G: the slice of the
      *> group is an elementary item, so the numeric value is moved to
      *> it, without its sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9GR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J   PIC X(5) JUSTIFIED RIGHT.
       01 AE  PIC XXBXX.
       01 NE  PIC NNBNN USAGE NATIONAL.
       01 ED  PIC ZZ9.
       01 NN  PIC 9(3) USAGE NATIONAL VALUE 5.
       01 G.
          05 G1 PIC X(4).
       01 SN  PIC S9(4) VALUE -2468.
       01 ND  PIC 9(3) VALUE 5.
       01 NZ  PIC ZZ9 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO J
           MOVE "A" TO J(1:3)
           DISPLAY "J=[" J "]"
           MOVE "ABCD" TO AE(1:5)
           DISPLAY "A=[" AE "]"
           MOVE N"ABCD" TO NE(1:5)
           IF NE(1:5) = N"ABCD "
              DISPLAY "B=NOT EDITED"
           ELSE
              DISPLAY "B=EDITED"
           END-IF
           MOVE "X1" TO ED(1:3)
           IF ED(1:3) = "X1 "
              DISPLAY "C=NOT EDITED"
           ELSE
              DISPLAY "C=EDITED"
           END-IF
           MOVE N"X1" TO NZ(1:3)
           IF NZ(1:3) = N"X1 "
              DISPLAY "E=NOT EDITED"
           ELSE
              DISPLAY "E=EDITED"
           END-IF
           IF ND(1:3) = 5
              DISPLAY "D=NUMERIC"
           ELSE
              DISPLAY "D=ALPHANUMERIC"
           END-IF
           IF NN(1:3) = 5
              DISPLAY "N=NUMERIC"
           ELSE
              DISPLAY "N=NATIONAL"
           END-IF
           MOVE SN TO G(1:4)
           DISPLAY "G=[" G "]"
           STOP RUN.
