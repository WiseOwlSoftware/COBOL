      *>--- conformance-case
      *> id: suite02-sqrt-standard-arithmetic-truncates-to-32-digits
      *> rules: [2002-RV-15.68.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.68.3 RV2: "When standard arithmetic is in effect, the
      *> returned value is the absolute value of the exact square root
      *> of argument-1 truncated to 32 digits, normalized, and stored in
      *> a standard intermediate data item."
      *> Derivation: the square root of 2 is
      *> 1.41421356237309504880168872420969807...; truncated to 32
      *> digits it is 1.4142135623730950488016887242096 (31 decimals).
      *> The move to ROOT, a resultant with no ROUNDED phrase, first
      *> rounds that 32-digit item to 31 digits (§2002:8.8.1.3.1.3 GR3:
      *> "When a standard intermediate data item is being moved to a
      *> resultant-identifier for which the ROUNDED phrase has not been
      *> specified"), as for the ROUNDED phrase: the dropped digit is 6,
      *> so 1.414213562373095048801688724210. ROOT holds 30 decimals, so
      *> the store keeps them all.
      *>   ROOT=[1.414213562373095048801688724210]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2SQR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG  PIC 9 VALUE 2.
       01  ROOT PIC 9.9(30).
       PROCEDURE DIVISION.
           COMPUTE ROOT = FUNCTION SQRT(ARG).
           DISPLAY "ROOT=[" ROOT "]".
           STOP RUN.
