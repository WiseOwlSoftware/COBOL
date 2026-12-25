      *>--- conformance-case
      *> id: pb153-allocate-restricted-returning-untyped
      *> rules: [2002-SR-14.8.3.2-4, 2014-SR-14.9.3.2-4, SR-14.9.3.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb153-allocate-restricted-returning-untyped-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR4: where
      *> data-name-2 is a restricted data-pointer, data-name-1 shall
      *> reference a typed data item. W is not typed. The control types
      *> it. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 W PIC X(8) BASED.
       01 P TYPE PTR-T.
       PROCEDURE DIVISION.
       MAIN.
<<         ALLOCATE W RETURNING P.
           STOP RUN.
