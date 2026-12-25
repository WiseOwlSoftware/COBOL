      *>--- conformance-case
      *> id: pointer-below-a-weak-type
      *> rules: [2002-SR-13.16.58.2-13, 2014-SR-13.18.60.2-14,
      *>    SR-13.18.60.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pointer-below-a-weak-type-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR13: "A USAGE clause with the OBJECT
      *> REFERENCE, POINTER, or PROGRAM-POINTER phrase may be specified
      *> only for an elementary data item with level 1 or subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> (§2014:13.18.60.2 SR14 and §2023:13.18.60.3 SR14 name more
      *> phrases.)
      *> The type declaration has no STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRWEAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  T TYPEDEF. 05 P USAGE POINTER. 05 N PIC 9.
       01  V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
