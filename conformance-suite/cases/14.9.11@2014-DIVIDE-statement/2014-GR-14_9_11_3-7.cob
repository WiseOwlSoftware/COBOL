      *>--- conformance-case
      *> id: 2014-GR-14_9_11_3-7
      *> rules: [2014-GR-14.9.11.3-7, 2014-SR-14.9.11.2-4,
      *>    GR-14.9.12.4-7, SR-14.9.12.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2014:14.9.11.3 GR7 (§2023:14.9.12.4 GR7): under standard-
      *> decimal arithmetic the remainder is the result of (dividend -
      *> (subsidiary-quotient * divisor)). The quotient is
      *> 411522630041152263004115226300.1961..., and the exact product of
      *> its integer part and the divisor has 60 digits. A standard-
      *> decimal intermediate data item holds 34 (§2014:8.8.1.5.1,
      *> §2023:8.8.1.5.2), so the product is
      *> 1234567890123456789012345678900.412 and the remainder 0.588.
      *> Fails if the remainder is calculated as in native arithmetic:
      *> 0.588477369958847736995884773700.
      *> §2014:14.9.11.2 SR4 (§2023:14.9.12.3 SR4) determines a composite
      *> of operands "When native arithmetic is in effect". It is not
      *> here, so the dividend with 31 integer digits and the divisor
      *> with 30 decimal digits are allowed. Fails if the program is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVGR7.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(31) VALUE 1234567890123456789012345678901.
       01 D PIC 9V9(30) VALUE 3.000000000000000000000000000001.
       01 T PIC 9(31).
       01 R PIC S9V9(30) SIGN IS LEADING SEPARATE.
       01 TE PIC Z(30)9.
       01 RE PIC +9.9(30).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE V BY D GIVING T REMAINDER R
              ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-DIVIDE
           MOVE T TO TE
           DISPLAY "T " TE
           MOVE R TO RE
           DISPLAY "R " RE
           STOP RUN.
