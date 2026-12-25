      *>--- conformance-case
      *> id: pb5705-address-of-strong-group-own-type
      *> rules: [2002-SR-8.4.2.11.2-4, 2014-SR-8.4.2.11.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB5705. §2002:8.4.2.11.2 SR4: "If identifier-1 references a
      *> strongly-typed group item, identifier-1 shall be defined with a TYPE
      *> clause referencing a type declaration described with the STRONG
      *> phrase." S and its subgroup G each carry their own TYPE clause, so
      *> ADDRESS OF either is legal; the same program with the operand a group
      *> that has no TYPE clause of its own is refused
      *> (pb5705-address-of-strong-subgroup-no-type). Why it can fail: the
      *> new refusal also catches a subgroup that has its own TYPE clause.
      *> K, of a type without STRONG, and P, a group without a TYPE clause,
      *> are no strongly-typed groups: a compiler that asks for STRONG, or
      *> for a TYPE clause, of every group refuses their addresses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5705A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-IN IS TYPEDEF STRONG.
           05 T-A PIC X(4).
       01  T-REC IS TYPEDEF STRONG.
           05 T-X PIC X(2).
           05 T-G TYPE T-IN.
       01  S TYPE T-REC.
       01  T-WK IS TYPEDEF.
           05 T-W PIC X.
       01  K TYPE T-WK.
       01  P.
           05 P-A PIC X(4).
       PROCEDURE DIVISION.
           IF ADDRESS OF S NOT = NULL DISPLAY "S-SET".
           IF ADDRESS OF T-G OF S NOT = NULL DISPLAY "G-SET".
           IF ADDRESS OF K NOT = NULL DISPLAY "K-SET".
           IF ADDRESS OF P NOT = NULL DISPLAY "P-SET".
           STOP RUN.
