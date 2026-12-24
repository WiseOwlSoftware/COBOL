      *>--- conformance-case
      *> id: GR-14_6_2_3_2-p4
      *> rules: [GR-14.6.2.3.2-p4]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.2.3.2: "Before data is placed in the initial state,
      *> the initial alphanumeric and national program collating
      *> sequences are determined as specified in 12.3.6,
      *> OBJECT-COMPUTER paragraph." LOW-VALUE is the character with
      *> the lowest ordinal position in the program collating sequence,
      *> so its value in a VALUE clause depends on that sequence. REV
      *> and NREV put Z at the lowest position. The comparisons are for
      *> equality, which no collating sequence changes.
      *> Fails if the data is initialized with the native sequences:
      *> the NOT Z lines print.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1 RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS REV FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X"
           ALPHABET NREV FOR NATIONAL IS N"Z" N"Y" N"X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 W PIC X(3) VALUE LOW-VALUE.
       LOCAL-STORAGE SECTION.
       01 L PIC X(3) VALUE LOW-VALUE.
       01 NL PIC N(3) VALUE LOW-VALUE.
       01 DT.
          05 EL OCCURS DYNAMIC CAPACITY CAP FROM 2 INITIALIZED.
             10 EN PIC N VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       M.
           ADD 1 TO D.
           IF W = "ZZZ" DISPLAY "STATIC Z"
           ELSE DISPLAY "STATIC NOT Z" END-IF.
           IF L = "ZZZ" DISPLAY "AUTOMATIC Z"
           ELSE DISPLAY "AUTOMATIC NOT Z" END-IF.
           IF NL = N"ZZZ" DISPLAY "NATIONAL Z"
           ELSE DISPLAY "NATIONAL NOT Z" END-IF.
           IF EN(1) = N"Z" AND EN(2) = N"Z" DISPLAY "TABLE Z"
           ELSE DISPLAY "TABLE NOT Z" END-IF.
           IF D = 1 CALL "N1".
           GOBACK.
       END PROGRAM N1.
