      *>--- conformance-case
      *> id: returning-display-boolean-to-a-bit-group
      *> rules: [GR-14.8.3.3-L3.2, 2014-SR-14.8.2.2-L3.2,
      *>    2002-SR-14.7.2.2-L3.2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: 2002-SR-14_7_2_2-L3_2
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 (§2014:14.8.2.2, §2023:14.8.3.3),
      *> "Additionally" 2): "A bit group item matches an elementary
      *> boolean data item of usage bit described with the same number
      *> of boolean positions." The group has 8 positions and the returning
      *> item too, but its usage is display.
      *> A compiler that compares class and number of positions alone
      *> accepts the marked line. Fails if it is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GU2M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 G1 PIC 1(4) USAGE BIT.
          05 G2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
<<         CALL "A26GU2S" AS NESTED RETURNING G
           IF G1 = B"1010"
              DISPLAY "G1 OK"
           ELSE
              DISPLAY "G1 BAD"
           END-IF
           IF G2 = B"0101"
              DISPLAY "G2 OK"
           ELSE
              DISPLAY "G2 BAD"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GU2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 1(8) USAGE DISPLAY.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"10100101" TO R
           GOBACK.
       END PROGRAM A26GU2S.
       END PROGRAM A26GU2M.
