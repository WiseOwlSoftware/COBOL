      *>--- conformance-case
      *> id: suite14_inspect_converting_signed_operand
      *> rules: [1985-GR-VI.6.18.4-3, 2002-GR-14.8.21.3-3,
      *>    2014-GR-14.9.21.3-4, GR-14.9.22.4-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.3 GR4 d (§1985:VI.6.18.4 GR3, §2002:14.8.21.3
      *> GR3, §2023:14.9.22.4 GR4): a signed numeric item that is
      *> identifier-6 is inspected "as though it had been moved to an
      *> unsigned numeric data item with length equal to the length of
      *> the signed item excluding any separate sign position".
      *> S1 holds -123, so the characters converted are 1, 2 and 3, and
      *> they become A, B and C. Were the sign left in the last digit,
      *> 3 would stay.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W49E5240.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC S9(3) VALUE -123.
       01  ABC PIC X(3) VALUE "ABC".
       01  T PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "-12334" TO T
           INSPECT T CONVERTING S1 TO ABC
           DISPLAY T
           STOP RUN.
