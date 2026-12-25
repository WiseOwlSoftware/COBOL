      *>--- conformance-case
      *> id: strong-groups-of-two-types-of-one-structure
      *> rules: [2002-SR-8.8.4.1.1-11, 2014-SR-8.8.4.1.1-11,
      *>    2002-SR-8.8.4.1.1.2-1, 2014-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong-groups-of-two-types-compared-control
      *>---
      *> §2002:8.8.4.1.1 SR11: a comparison is defined for "Two
      *> strongly-typed operands of the same type." §2002:8.5.3: "Two
      *> type declarations are considered equivalent when they have
      *> the same type-name, and" their elementary items correspond.
      *> Each type has one item PIC X(3), and the type-names differ.
      *> Fails if the structure of the two groups is compared and not
      *> their type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTWIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR TYPEDEF STRONG.
           05  PA PIC X(3).
       01  T-TWIN TYPEDEF STRONG.
           05  WA PIC X(3).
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
