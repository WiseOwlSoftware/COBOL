      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-3-legal
      *> rules: [2014-SR-14.9.12.2-3, 2002-SR-14.8.12.2-3,
      *>    SR-14.9.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.12.2 SR3 (§2002:14.8.12.2 SR3, §2023:14.9.13.3 SR3):
      *> an alphabet-name may be specified when the identifiers of the
      *> THROUGH phrase are of class alphabetic. L and H are; AL runs
      *> from Z to A, so B is in the range C to A by that alphabet alone.
      *> Fails if the alphabet is refused with alphabetic identifiers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51F2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"CBA"
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC A VALUE "B".
       01 L PIC A VALUE "C".
       01 H PIC A VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
             WHEN L THRU H IN AL DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
