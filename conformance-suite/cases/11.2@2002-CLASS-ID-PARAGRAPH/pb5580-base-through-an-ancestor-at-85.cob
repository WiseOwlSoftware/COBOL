      *>--- conformance-case
      *> id: pb5580-base-through-an-ancestor-at-85
      *> rules: [2002-GR-11.2.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The below-edition twin of pb5580_base_through_an_ancestor
      *> (kb/Work PB5580): a class whose INHERITS clause names two
      *> superclasses, reaching the standard class BASE only through
      *> the second, is object orientation, a COBOL-2002 introduction,
      *> so at --std 85 the class definition itself is refused
      *> (COBOL0900). From 2002 it compiles and runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58WZ.
       END CLASS P58WZ.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WA INHERITS FROM P58WZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WZ.
       END CLASS P58WA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WB INHERITS FROM P58WZ BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WZ
           CLASS BASE.
       END CLASS P58WB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WC INHERITS FROM P58WA P58WB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WA
           CLASS P58WB.
       END CLASS P58WC.
