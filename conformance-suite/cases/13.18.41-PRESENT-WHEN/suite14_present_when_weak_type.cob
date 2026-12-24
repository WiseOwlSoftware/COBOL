      *>--- conformance-case
      *> id: suite14_present_when_weak_type
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.41.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item."
      *> The legal side: T is a type declaration without the STRONG
      *> phrase, so R is a group item but not a strongly-typed one, and
      *> both the subordinate group G and the elementary item B may
      *> have the clause.
      *> The contents of A and B are not numeric. An item whose
      *> condition is true is checked by the VALIDATE statement and is
      *> invalid on format, which SA and SB show as E; an item whose
      *> condition is false, and its subordinate items, are not
      *> processed, and SA or SB is initialized to a space
      *> (§2014:13.18.41.3 GR5, §2014:13.18.62.3 GR6, GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PWWKT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  G PRESENT WHEN W-G = "Y".
               10  A PIC 9(2).
           05  B PIC 9 PRESENT WHEN W-B = "Y".
       01  W-G PIC X.
       01  W-B PIC X.
       01  R TYPE T.
       01  S.
           05  SA PIC X VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR A OF R.
           05  SB PIC X VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR B OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XYZ" TO R
           MOVE "Y" TO W-G
           MOVE "Y" TO W-B
           PERFORM TRY-P
           MOVE "N" TO W-B
           PERFORM TRY-P
           MOVE "N" TO W-G
           MOVE "Y" TO W-B
           PERFORM TRY-P
           STOP RUN.
       TRY-P.
           MOVE "**" TO S
           VALIDATE R
           DISPLAY W-G W-B " [" SA "][" SB "]".
