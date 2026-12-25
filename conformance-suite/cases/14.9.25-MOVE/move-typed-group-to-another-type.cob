      *>--- conformance-case
      *> id: move-typed-group-to-another-type
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move_typed_group_to_same_type
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR2, the same in §2014:14.9.24.2 SR2 and
      *> §2002:14.8.24.2 SR2: "If identifier-2 references a
      *> strongly-typed group item, identifier-1 shall be specified
      *> and be described as a group item of the same type." O-SND is
      *> of the type OTHER-T, which has the layout of PAIR-T and
      *> another name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVOTHTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF STRONG.
          05 P1 PIC X(3).
       01 OTHER-T TYPEDEF STRONG.
          05 O1 PIC X(3).
       01 O-SND TYPE OTHER-T.
       01 T-SND TYPE PAIR-T.
       01 T-RCV TYPE PAIR-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO P1 OF T-SND
           MOVE "XYZ" TO O1 OF O-SND
<<       MOVE O-SND TO T-RCV
           DISPLAY "[" P1 OF T-RCV "]"
           STOP RUN.
