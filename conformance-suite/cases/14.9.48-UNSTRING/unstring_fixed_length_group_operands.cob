      *>--- conformance-case
      *> id: unstring_fixed_length_group_operands
      *> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.44.2 SR10: "Identifier-1, identifier-2,
      *> identifier-3, identifier-4 or identifier-5, shall not
      *> reference a variable-length group." The legal side: each of
      *> the five references a group with no item of dynamic length or
      *> dynamic capacity, so no variable-length group, and the
      *> statement treats it as the alphanumeric item it is.
      *>
      *> AB--CD==EF is split at the two characters of D-GRP and at the
      *> two of E-GRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-GRP.
           05  S1 PIC X(4) VALUE "AB--".
           05  S2 PIC X(6) VALUE "CD==EF".
       01  D-GRP.
           05  D1 PIC X VALUE "-".
           05  D2 PIC X VALUE "-".
       01  E-GRP.
           05  E1 PIC X VALUE "=".
           05  E2 PIC X VALUE "=".
       01  R-GRP.
           05  R1 PIC X(2).
           05  R2 PIC X.
       01  I-GRP.
           05  I1 PIC X.
           05  I2 PIC X.
       01  T PIC X(3).
       01  J PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S-GRP DELIMITED BY D-GRP OR E-GRP
               INTO R-GRP DELIMITER IN I-GRP
                    T DELIMITER IN J.
           DISPLAY "[" R-GRP "][" I-GRP "]".
           DISPLAY "[" T "][" J "]".
           STOP RUN.
