      *>--- conformance-case
      *> id: present_when_in_a_plain_group_of_a_weak_type
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of present-when-in-a-plain-group-of-a-strong-type:
      *> the same entries in a type declaration without the STRONG
      *> phrase, so that no group here is strongly-typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWPGW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  T TYPEDEF.
           05  G.
<<             10  A PIC X PRESENT WHEN W = "Y".
       01  R TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO A OF G OF R
           DISPLAY A OF G OF R
           STOP RUN.
