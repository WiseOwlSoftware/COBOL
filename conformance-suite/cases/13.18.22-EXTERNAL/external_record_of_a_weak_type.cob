      *>--- conformance-case
      *> id: external_record_of_a_weak_type
      *> rules: [SR-13.18.22.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR5: "When a record description is an
      *> external item, any associated type declaration that is
      *> strongly typed shall also be external." Each of the two
      *> conditions holds here alone: the type TW of the external
      *> record R is not strongly typed, and the record S of the
      *> strongly typed type TS is not external. Neither type is
      *> external and the program is legal.
      *> Fails if a compiler asks the EXTERNAL clause of every type of
      *> an external record, or of every strongly typed type
      *> declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTWEAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TW TYPEDEF.
           05  X PIC X.
       01  TS TYPEDEF STRONG.
           05  X PIC X.
       01  R TYPE TW EXTERNAL.
       01  S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X OF R
           MOVE "B" TO X OF S
           DISPLAY X OF R X OF S
           STOP RUN.
