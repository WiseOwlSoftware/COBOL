      *>--- conformance-case
      *> id: pb7980-varying-by-float-zero
      *> rules: [SR-14.9.28.3-6, 2014-SR-14.9.27.2-7,
      *>     2002-SR-14.8.27.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A floating-point zero in the BY phrase. "The
      *> literal in the BY phrase shall not be zero" (§2002:14.8.27.2
      *> SR7, §2014:14.9.27.2 SR7, §2023:14.9.28.3 SR6). "The value of
      *> a floating-point numeric literal is the algebraic product of
      *> the value of its significand and the quantity derived by
      *> raising ten to the power of the exponent" (§2023:8.3.3.3.3
      *> GR5). The value of 0.0E0 is zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980PZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9 VALUE 0.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING X FROM 0 BY 0.0E0 UNTIL N > 3
              ADD 1 TO N
           END-PERFORM
           DISPLAY "NOT REFUSED"
           STOP RUN.
