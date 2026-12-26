      *>--- conformance-case
      *> id: redefines-strongly-typed-group-subject
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_absent_beside_a_strongly_typed_group
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> H is a strongly-typed group item and the subject of an entry
      *> with a REDEFINES clause. No program breaks this rule alone: a
      *> group item is strongly typed by a TYPE clause of its own,
      *> which is not specified with a REDEFINES clause either
      *> (§2023:13.16.3 SR14, §2014:13.16.2 SR14, §2002:13.14.2 SR13),
      *> or because it "is subordinate to a group item described with
      *> the TYPE clause that references a type declaration specifying
      *> the STRONG phrase" (§2023:8.5.3.1), and then data-name-2 is so
      *> too, which SR14 forbids. Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
           05 S1 PIC X(4).
       01 X PIC X(4).
<<     01 H REDEFINES X TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
