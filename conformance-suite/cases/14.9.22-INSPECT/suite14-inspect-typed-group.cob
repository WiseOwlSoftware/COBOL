      *>--- conformance-case
      *> id: suite14-inspect-typed-group
      *> rules: [2002-SR-14.8.21.2-1, 2014-SR-14.9.21.2-1,
      *>    SR-14.9.22.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_inspect_typed_group_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.2 SR1: "Identifier-1 shall reference either an
      *> alphanumeric or national group item or an elementary item
      *> described implicitly or explicitly as usage display or
      *> national." T is a strongly-typed group item, which is none of
      *> these.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3E7DA9D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TY TYPEDEF STRONG.
           02  T-A PIC X(3).
           02  T-B PIC X(3).
       01  T TYPE TY.
       01  G.
           02  G-A PIC X(3) VALUE "AXB".
           02  G-B PIC X(3) VALUE "CDE".
       01  N PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AXB" TO T-A OF T
           MOVE "XXX" TO T-B OF T
           INSPECT G TALLYING N FOR ALL "X"
<<         INSPECT T TALLYING N FOR ALL "X"
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
