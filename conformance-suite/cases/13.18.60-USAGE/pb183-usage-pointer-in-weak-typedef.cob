      *>--- conformance-case
      *> id: pb183-usage-pointer-in-weak-typedef
      *> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
      *>    2002-SR-13.16.58.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb183-usage-pointer-in-strong-typedef
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: the POINTER phrase "may be specified
      *> only for an elementary data item at level 1 or an elementary
      *> data item subordinate to a type declaration that includes the
      *> STRONG phrase" (§2014:13.18.60.2 SR14 and §2002:13.16.58.2
      *> SR13 likewise). The type declaration W has no STRONG phrase, so
      *> the entry of WP is the violation; the two entries with TYPE W
      *> break no rule. Fails if the program is accepted with no
      *> diagnostic at the marked entry, as by a compiler that asks for
      *> a type declaration and not for the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB183D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W IS TYPEDEF.
<<        05 WP USAGE POINTER.
          05 WA PIC X(4).
       01 V1 TYPE W.
       01 V2 TYPE W.
       PROCEDURE DIVISION.
       MAIN-P.
           SET WP IN V1 TO NULL
           SET WP IN V2 TO NULL
           DISPLAY "DONE"
           STOP RUN.
