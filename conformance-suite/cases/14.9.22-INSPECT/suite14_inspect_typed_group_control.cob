      *>--- conformance-case
      *> id: suite14_inspect_typed_group_control
      *> rules: [2002-SR-14.8.21.2-1, 2014-SR-14.9.21.2-1,
      *>    SR-14.9.22.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-inspect-typed-group: §2014:14.9.21.2 SR1
      *> (§2002:14.8.21.2 SR1, §2023:14.9.22.3 SR1) allows as
      *> identifier-1 an alphanumeric group item and an elementary item
      *> of usage display. G has one X. The one X of T-A, an elementary
      *> item inside a strongly-typed group, is counted with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W240E245.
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
           INSPECT T-A OF T TALLYING N FOR ALL "X"
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
