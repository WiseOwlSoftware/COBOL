      *>--- conformance-case
      *> id: present-when-in-a-plain-group-of-a-strong-type
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: present_when_in_a_plain_group_of_a_weak_type
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.41.3 SR1, §2014:13.18.41.2 SR1,
      *> §2002:13.16.39.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item."
      *> G has no type of its own; the strongly-typed group is the one
      *> above it, and A is subordinate to that one too. Fails if only
      *> the group directly above the item is asked for its type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWPGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  T TYPEDEF STRONG.
           05  G.
<<             10  A PIC X PRESENT WHEN W = "Y".
       01  R TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO A OF G OF R
           DISPLAY A OF G OF R
           STOP RUN.
