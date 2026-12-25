      *>--- conformance-case
      *> id: pb153-allocate-strong-group-unrestricted-returning
      *> rules: [2002-SR-14.8.3.2-5, 2014-SR-14.9.3.2-5, SR-14.9.3.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb153-allocate-strong-group-unrestricted-returning-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR5: where
      *> data-name-1 is a strongly-typed group item, data-name-2 shall
      *> be restricted to its type. P is an unrestricted pointer. The
      *> control restricts it. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
<<         ALLOCATE V RETURNING P.
           STOP RUN.
