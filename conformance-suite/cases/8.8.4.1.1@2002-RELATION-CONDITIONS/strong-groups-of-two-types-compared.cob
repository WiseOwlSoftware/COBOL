      *>--- conformance-case
      *> id: strong-groups-of-two-types-compared
      *> rules: [2002-SR-8.8.4.1.1.2-1, 2014-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1, 2002-SR-8.8.4.1.1-11, 2014-SR-8.8.4.1.1-11,
      *>    GR-8.8.4.2.1-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "the types of the
      *>    two operands are named in their data description entries"}
      *> control: strong-groups-of-two-types-compared-control
      *>---
      *> §2002:8.8.4.1.1.2 SR1: "If either identifier-1 or identifier-2
      *> is a strongly-typed group, both operands shall be of the same
      *> type." Both are strongly typed, and their two types differ in
      *> the length of the one element, so they are not equivalent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTWOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR TYPEDEF STRONG.
           05  PA PIC X(3).
       01  T-TWIN TYPEDEF STRONG.
           05  WA PIC X(4).
       01  S1 TYPE T-PAIR.
       01  S2 TYPE T-PAIR.
       01  S3 TYPE T-TWIN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO PA OF S1 PA OF S2 WA OF S3
<<         IF S1 = S3
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           STOP RUN.
