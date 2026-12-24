      *>--- conformance-case
      *> id: suite14-occurs-dynamic-to-above-maximum
      *> rules: [SR-13.18.38.3-29, 2014-SR-13.18.38.2-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR29: "The implementor shall specify a maximum
      *> permissible value for integer-4 and integer-5. Their values
      *> shall not exceed this maximum value."
      *> The maximum this implementation specifies for integer-4 and
      *> integer-5 is 1,073,741,823 (docs/conformance, DOC-A.1-60);
      *> integer-5 is one more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1JB2V9C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC
             FROM 1 TO 1073741824.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
