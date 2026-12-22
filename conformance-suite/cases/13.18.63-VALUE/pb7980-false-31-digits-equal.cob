      *>--- conformance-case
      *> id: pb7980-false-31-digits-equal
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>     2002-SR-13.16.61.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A FALSE literal equal to a 31-digit value.
      *> "The value of literal-4 shall not be equal to the value of
      *> any occurrence of literal-2" (§2002:13.16.61.2 SR19,
      *> §2014:13.18.63.2 SR22, §2023:13.18.63.3 SR27), nor lie in a
      *> THROUGH range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980FD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 5.
          88 C VALUE
             1234567890123456789012345678901
             WHEN SET TO FALSE
             1234567890123456789012345678901.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
