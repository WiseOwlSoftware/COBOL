      *>--- conformance-case
      *> id: occurs-key-under-a-strongly-typed-occurs-group
      *> rules: [2002-SR-13.16.36.2-4, 2014-SR-13.18.38.2-4,
      *>    SR-13.18.38.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-key-under-a-strongly-typed-occurs-group-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR4 (§2002:13.16.36.2 SR4, §2023:13.18.38.3
      *> SR4): "If data-name-2 is subordinate to an alphanumeric group
      *> item, bit group item, national group item, or strongly-typed
      *> group item that is subordinate to the entry containing the
      *> OCCURS clause, that group item shall not contain an OCCURS
      *> clause."
      *> The key K is an item of G, a group of a type declared with the
      *> STRONG phrase, which contains an OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 K PIC X.
       01  RT TYPEDEF STRONG.
<<         05 T OCCURS 3 ASCENDING K. 10 G TYPE ST OCCURS 2.
       01  R TYPE RT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
