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
      *> COMPUTE with no ROUNDED truncates it again into the receiving
      *> item, which holds 30 decimals: 1.414213562373095048801688724209.
      *> The 31st and later decimals, 6 and then 9, never carry.
      *>   ROOT=[1.414213562373095048801688724209]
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
