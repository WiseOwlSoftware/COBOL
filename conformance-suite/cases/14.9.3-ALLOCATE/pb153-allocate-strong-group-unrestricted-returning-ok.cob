      *>--- conformance-case
      *> id: pb153-allocate-strong-group-unrestricted-returning-ok
      *> rules: [2002-SR-14.8.3.2-5, 2014-SR-14.9.3.2-5, SR-14.9.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb153-allocate-strong-group-unrestricted-returning:
      *> the same program with the violation removed.
      *> VW is of a type that is not strong: the rule holds when
      *> data-name-1 "references a strongly-typed group item", so its
      *> ALLOCATE may return into a pointer that is not restricted.
      *> Fails if the rule is applied to every typed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 PT TYPEDEF USAGE POINTER TO TPT.
       01 P TYPE PT.
       01 WKT TYPEDEF.
          05 G PIC 9(4).
       01 VW TYPE WKT BASED.
       01 PU USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           ALLOCATE V RETURNING P.
           ALLOCATE VW RETURNING PU.
           STOP RUN.
