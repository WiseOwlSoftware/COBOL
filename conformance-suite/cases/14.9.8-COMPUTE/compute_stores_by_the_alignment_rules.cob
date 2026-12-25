      *>--- conformance-case
      *> id: compute_stores_by_the_alignment_rules
      *> rules: [GR-14.9.8.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.4 GR2: the value "is then stored, in conformance
      *> with the specifications in 14.6.8, Alignment and transfer of
      *> data into data items". §2023:14.6.8.2: "the data is aligned by decimal
      *> point and is transferred to the receiving digits with zero
      *> fill or truncation on either end as required."
      *> The value 12.75 goes to four items of different pictures:
      *>   9(4)V9(3)  zero fill on both ends        0012750
      *>   99V9       truncation on the right       127
      *>   ZZ9        an edited item, no fraction   " 12"
      *>   9(3)       truncation of the fraction    012
      *> The digits are read through alphanumeric redefinitions, which
      *> have no decimal point. Fails if the digits are stored from
      *> one end of the item without regard to the decimal point.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPALGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC 9(4)V9(3) USAGE DISPLAY.
       01 X1 REDEFINES R1 PIC X(7).
       01 R2 PIC 99V9 USAGE DISPLAY.
       01 X2 REDEFINES R2 PIC X(3).
       01 R3 PIC ZZ9.
       01 R4 PIC 9(3) USAGE DISPLAY.
       01 X4 REDEFINES R4 PIC X(3).
       01 A PIC 99V9 VALUE 12.5.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R1 R2 R3 R4 = A + 0.25
           DISPLAY "[" X1 "] [" X2 "] [" R3 "] [" X4 "]"
           STOP RUN.
