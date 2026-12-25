      *>--- conformance-case
      *> id: pb5972-data-name-unqualified-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.2.2.1.1-L2.4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5972-data-name-unqualified-85-control
      *>---
      *> §1985:IV.4.2.2.1.1 puts "condition-names, data-names, and
      *> record-names" in one disjoint set, and §1985:IV.4.3.8.1
      *> SRL2.1: "For each nonunique user-defined name that is
      *> explicitly referenced, uniqueness must be established through
      *> a sequence of qualifiers which precludes any ambiguity of
      *> reference." The marked line names neither the data item X nor
      *> the condition-name X uniquely.
      *> Fails if X is looked up among the data-names alone; such a
      *> program shows 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F           PIC 9 VALUE 1.
               88  X       VALUE 1.
       01  R2.
           05  X           PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-1.
<<         DISPLAY X.
           STOP RUN.
