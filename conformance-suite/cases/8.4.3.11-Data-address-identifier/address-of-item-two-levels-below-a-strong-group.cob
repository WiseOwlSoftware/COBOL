      *>--- conformance-case
      *> id: address-of-item-two-levels-below-a-strong-group
      *> rules: [SR-8.4.3.11.3-2, 2014-SR-8.4.2.11.2-2,
      *>    2002-SR-8.4.2.11.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address_of_item_two_levels_below_a_weak_group
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR2 (§2014:8.4.2.11.2 SR2, §2002:8.4.2.11.2
      *> SR2): "Identifier-1 shall not reference an object reference or
      *> an elementary item subordinate to a strongly-typed group item."
      *> T-A is subordinate to S, of a STRONG type, through T-G, a group
      *> without a TYPE clause.
      *> Fails if only the group directly above T-A is asked for a TYPE
      *> clause of a STRONG type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC IS TYPEDEF STRONG.
           05  T-G.
               10  T-A PIC X(4).
       01  S TYPE T-REC.
       01  P USAGE POINTER.
       01  VIEW PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO T-A OF S
<<         SET P TO ADDRESS OF T-A OF S
           SET ADDRESS OF VIEW TO P
           DISPLAY VIEW
           STOP RUN.
