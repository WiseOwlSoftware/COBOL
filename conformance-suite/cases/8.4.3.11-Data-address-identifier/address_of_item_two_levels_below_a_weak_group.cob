      *>--- conformance-case
      *> id: address_of_item_two_levels_below_a_weak_group
      *> rules: [SR-8.4.3.11.3-2, 2014-SR-8.4.2.11.2-2,
      *>    2002-SR-8.4.2.11.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-item-two-levels-below-a-strong-group:
      *> the type has no STRONG phrase, so the address of T-A may be
      *> taken, and VIEW is the item T-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRTWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-REC IS TYPEDEF.
           05  T-G.
               10  T-A PIC X(4).
       01  S TYPE T-REC.
       01  P USAGE POINTER.
       01  VIEW PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO T-A OF S
           SET P TO ADDRESS OF T-A OF S
           SET ADDRESS OF VIEW TO P
           DISPLAY VIEW
           STOP RUN.
