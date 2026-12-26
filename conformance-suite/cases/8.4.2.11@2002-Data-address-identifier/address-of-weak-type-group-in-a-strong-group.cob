      *>--- conformance-case
      *> id: address-of-weak-type-group-in-a-strong-group
      *> rules: [2002-SR-8.4.2.11.2-4, 2014-SR-8.4.2.11.2-5]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: address_of_strong_type_group_in_a_strong_group
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.11.2 SR4 (§2014:8.4.2.11.2 SR5): "If identifier-1
      *> references a strongly-typed group item, identifier-1 shall be
      *> defined with a TYPE clause referencing a type declaration
      *> described with the STRONG phrase." T-G is subordinate to S, of
      *> a STRONG type, so it is a strongly-typed group item; it is
      *> defined with a TYPE clause, and the type declaration T-WK has
      *> no STRONG phrase.
      *> Fails if a TYPE clause of T-G is asked for and the STRONG
      *> phrase of its type is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRWKT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-WK IS TYPEDEF.
           05  T-W PIC X(4).
       01  T-REC IS TYPEDEF STRONG.
           05  T-X PIC X(2).
           05  T-G TYPE T-WK.
       01  S TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF ADDRESS OF T-G OF S NOT = NULL
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
