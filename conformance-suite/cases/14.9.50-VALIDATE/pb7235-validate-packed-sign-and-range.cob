      *>--- conformance-case
      *> id: pb7235-validate-packed-sign-and-range
      *> rules: [DOC-A.1-86, GR-13.18.60.4-3, GR-14.9.50.4-6,
      *>    2014-GR-13.18.40.3-14, 2014-DOC-A.1-79]
      *> accept: {from: 2002}
      *> requires: [A.3-23, A.3-46, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: which contents of a BINARY or PACKED-DECIMAL item
      *> are invalid on format is implementor-defined (§2023:13.18.60.4
      *> GR3, §2002:13.16.58.3 GR3), and every flag shown rests on it.
      *> ISO §2023:13.18.60.4 GR3: the rules for checking content against
      *> the USAGE clause are implementor-defined. WiseOwl's (DOC-A.1-86):
      *> a PACKED-DECIMAL item is invalid on format unless every digit
      *> half-byte is 0 thru 9, the sign half-byte is C, D or F, and its
      *> value is in the range its PICTURE implies (the class condition's
      *> own NUMERIC test, §2023:8.8.4.4.4 GR3 n) 1. c.). Stage five
      *> raises EC-VALIDATE-FORMAT for an invalid item (§2023:14.9.50.4
      *> GR6 e).
      *> Expected: 1 (unsigned, -999) FORMAT; 2 (unsigned, zero with D)
      *> nothing; 3, 4, 5 (sign A, B, E) FORMAT; 6 (sign C) nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7235PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  U3  PIC 999 PACKED-DECIMAL.
       01  C.
           05  S3  PIC S999 PACKED-DECIMAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F1.
           DISPLAY "  EC-VALIDATE-FORMAT".
       END DECLARATIVES.
       MAIN SECTION.
       M.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE X"999D" TO A
           DISPLAY "1 unsigned 999D"
           VALIDATE A
           MOVE X"000D" TO A
           DISPLAY "2 unsigned 000D"
           VALIDATE A
           MOVE X"999A" TO C
           DISPLAY "3 signed 999A"
           VALIDATE C
           MOVE X"999B" TO C
           DISPLAY "4 signed 999B"
           VALIDATE C
           MOVE X"999E" TO C
           DISPLAY "5 signed 999E"
           VALIDATE C
           MOVE X"999C" TO C
           DISPLAY "6 signed 999C"
           VALIDATE C
           STOP RUN.
