      *>--- conformance-case
      *> id: move-group-to-group-of-other-strong-type
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-group-to-group-of-other-strong-type-control
      *>---
      *> The leg of §2002:14.8.24.2 SR2, §2014:14.9.24.2 SR2,
      *> §2023:14.9.25.3 SR2: the sender is a strongly-typed group item
      *> of another type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVOTHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 A1 PIC X(3).
          05 A2 PIC 9(2).
       01 T2 TYPEDEF STRONG.
          05 B1 PIC X(3).
          05 B2 PIC 9(2).
       01 V1 TYPE T1.
       01 V2 TYPE T2.
       01 V3 TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO A1 OF V3 B1 OF V2.
           MOVE 12 TO A2 OF V3 B2 OF V2.
<<         MOVE V2 TO V1.
           DISPLAY "DONE".
           STOP RUN.
