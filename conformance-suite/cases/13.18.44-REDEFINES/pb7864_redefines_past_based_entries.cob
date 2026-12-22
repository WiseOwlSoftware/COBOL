      *>--- conformance-case
      *> id: pb7864_redefines_past_based_entries
      *> rules: [SR-13.18.44.3-10, 2002-SR-13.16.42.2-11,
      *>     2014-SR-13.18.44.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7864. A redefinition follows data-name-2 "without
      *> intervening entries that define new storage areas" (2002
      *> 13.16.42.2 SR11, 2014 13.18.44.2 SR10, 2023 13.18.44.3 SR10).
      *> A based entry defines "a template that is dynamically
      *> associated with storage through an implicit data-address
      *> pointer" (2002 13.16.5.3 GR1, 2014 13.18.5.3 GR1, 2023
      *> 13.18.5.4 GR1): it defines no storage area, so it may stand
      *> between the two. Written here: BASED on an elementary item, on
      *> a group, beside TYPE and on a level 77, and a BASED copied by
      *> SAME AS. B and D share the storage of A and C, and the area
      *> ALLOCATE gives K2 is another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38BASED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF PIC X(2).
       01 A PIC X(2) VALUE "ab".
       01 K1 PIC X BASED.
       01 K2 BASED.
          05 K2A PIC X(3).
       01 K3 TYPE TB BASED.
       01 K4 SAME AS K1.
       01 B REDEFINES A PIC X(2).
       77 C PIC X(2) VALUE "cd".
       77 K5 PIC X BASED.
       77 D REDEFINES C PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY B D.
           MOVE "yz" TO B.
           MOVE "wx" TO D.
           DISPLAY A C.
           ALLOCATE K2.
           MOVE "pqr" TO K2.
           DISPLAY K2A A.
           STOP RUN.
