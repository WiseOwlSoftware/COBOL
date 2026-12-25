      *>--- conformance-case
      *> id: pb7030_add_operand_kinds_85
      *> rules: [1985-SR-VI.6.6.3-1, 1985-SR-VI.6.6.3-2,
      *>     1985-SR-VI.6.6.3-3, 1985-FMT-VI.6.6.2,
      *>    1985-GR-VI.6.4.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR1 - formats 1 and 2: each identifier is an
      *> elementary numeric item, and after GIVING an elementary
      *> numeric or numeric edited item; format 3: each identifier is a
      *> group item. SR2 - each literal is a numeric literal. SR3 - the
      *> composite of operands is at most 18 digits: L7 (format 1),
      *> L8 (format 2: 18 digit operands, the GIVING item excluded) and
      *> L9 (format 3: an 18 digit corresponding pair) each reach 18.
      *> §1985:VI.6.6.4 GR1 - format 1: the operands before TO are
      *> summed in a temporary and added to each receiver: L1 ADD A B 3
      *> TO C D leaves C 38 (5 + 33) and D 34 (1 + 33).
      *> §1985:VI.6.6.4 GR2 - format 2: the operands before GIVING are
      *> summed and stored in each receiver: L2 ADD A B TO C GIVING ED
      *> ED2 stores 10 + 20 + 38 = 68 in the edited item ED (" 68") and
      *> in ED2 ("068.0").
      *> §1985:VI.6.6.4 GR3 - format 3: L3 ADD CORRESPONDING G1 TO G2
      *> adds X (1 + 11 = 12) and Y (2 + 22 = 24) and leaves W alone.
      *> ROUNDED and the size error phrases (§1985:VI.6.4.1,
      *> §1985:VI.6.4.2): L4 ADD 1.25 TO R1 ROUNDED stores 1.3; L5 ADD
      *> 70 TO C overflows PIC 99, takes ON SIZE ERROR and leaves C at
      *> 38; L6 ADD 1 TO C takes NOT ON SIZE ERROR, C 39. L7: 999999999999999990 + 9 is 999999999999999999;
      *> L8: 10 to the 17th twice is 200000000000000000; L9: 5 * 10 to
      *> the 17th plus 4 * 10 to the 17th is 900000000000000000.
      *> L10, format 3 with ROUNDED: 1.26 + 1.0 = 2.26, and V OF J2 with
      *> one decimal place takes 2.3 (2.2 if ROUNDED has no effect).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030H1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 10.
       01  B PIC 99 VALUE 20.
       01  C PIC 99 VALUE 5.
       01  D PIC 99 VALUE 1.
       01  ED PIC ZZ9.
       01  ED2 PIC 999.9.
       01  R1 PIC 99V9 VALUE 0.
       01  R1E PIC Z9.9.
       01  G1.
           05  X PIC 99 VALUE 11.
           05  Y PIC 99 VALUE 22.
           05  Z PIC 99 VALUE 33.
       01  G2.
           05  X PIC 99 VALUE 1.
           05  Y PIC 99 VALUE 2.
           05  W PIC 99 VALUE 9.
       01  N18 PIC 9(18) VALUE 999999999999999990.
       01  C-E PIC ZZ9.
       01  NA PIC X(18).
       01  K1 PIC 9(18) VALUE 100000000000000000.
       01  K2 PIC 9(18) VALUE 100000000000000000.
       01  K3 PIC 9(18).
       01  H1.
           05  K PIC 9(18) VALUE 500000000000000000.
       01  H2.
           05  K PIC 9(18) VALUE 400000000000000000.
       01  D-E PIC ZZ9.
       01  X-E PIC ZZ9.
       01  Y-E PIC ZZ9.
       01  W-E PIC ZZ9.
       01  J1.
           05  V PIC 9V99 VALUE 1.26.
       01  J2.
           05  V PIC 9V9 VALUE 1.0.
       01  V-E PIC 9.9.
       PROCEDURE DIVISION.
       P1.
           ADD A B 3 TO C D.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY "L1 " C-E " " D-E.
           ADD A B TO C GIVING ED ED2.
           DISPLAY "L2 " ED " " ED2.
           ADD CORRESPONDING G1 TO G2.
           MOVE X OF G2 TO X-E
           MOVE Y OF G2 TO Y-E
           MOVE W TO W-E
           DISPLAY "L3 " X-E " " Y-E " " W-E.
           ADD 1.25 TO R1 ROUNDED.
           MOVE R1 TO R1E
           DISPLAY "L4 " R1E.
           ADD 70 TO C
               ON SIZE ERROR DISPLAY "L5 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L5 NO SIZE ERROR"
           END-ADD.
           MOVE C TO C-E
           DISPLAY "L5 " C-E.
           ADD 1 TO C
               ON SIZE ERROR DISPLAY "L6 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L6 NO SIZE ERROR"
           END-ADD.
           MOVE C TO C-E
           DISPLAY "L6 " C-E.
           ADD 9 TO N18.
           MOVE N18 TO NA
           DISPLAY "L7 " NA.
           ADD K1 K2 GIVING K3.
           MOVE K3 TO NA
           DISPLAY "L8 " NA.
           ADD CORR H1 TO H2.
           MOVE K OF H2 TO NA
           DISPLAY "L9 " NA.
           ADD CORRESPONDING J1 TO J2 ROUNDED.
           MOVE V OF J2 TO V-E
           DISPLAY "L10 " V-E.
           STOP RUN.
