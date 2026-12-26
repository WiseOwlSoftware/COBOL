      *>--- conformance-case
      *> id: address_of_strong_type_group_in_a_strong_group
      *> rules: [2002-SR-8.4.2.11.2-4, 2014-SR-8.4.2.11.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of address-of-weak-type-group-in-a-strong-group:
      *> the type T-WK is described with the STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRWKTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-WK IS TYPEDEF STRONG.
           05  T-W PIC X(4).
       01  T-REC IS TYPEDEF STRONG.
           05  T-X PIC X(2).
           05  T-G TYPE T-WK.
       01  S TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ADDRESS OF T-G OF S NOT = NULL
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
