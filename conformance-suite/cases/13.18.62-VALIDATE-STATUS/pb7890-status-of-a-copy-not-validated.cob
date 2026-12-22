      *>--- conformance-case
      *> id: pb7890-status-of-a-copy-not-validated
      *> rules: [SR-13.18.62.3-4, 2002-SR-13.16.60.2-3,
      *>    GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> §2023:13.18.62.3 SR4: "The data item referenced by
      *> identifier-2 shall be the operand of a VALIDATE statement, or
      *> shall be subordinate to such an item." R1 and R2 each have the
      *> clause of their type (§2023:13.18.57.4 GR1), and the VN of R2
      *> is validated by no statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 V.
             10 VN PIC 9(2).
          05 S PIC X VALIDATE-STATUS "E" WHEN ERROR FOR VN.
       01 R1 TYPE T.
       01 R2 TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XY" TO V OF R1
           VALIDATE V OF R1
           STOP RUN.
