      *>--- conformance-case
      *> id: redefines_target_without_any_length
      *> rules: [SR-13.18.44.3-16, 2014-SR-13.18.44.2-16,
      *>    2002-SR-13.16.42.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR16: "Data-name-2 shall not be described
      *> with the ANY LENGTH clause."
      *> The control of l1c24-redefines-any-length-target: the same
      *> program with the violation removed (the redefined item has no
      *> ANY LENGTH clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C059.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C060.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 M REDEFINES L PIC X.
       PROCEDURE DIVISION USING BY REFERENCE L.
       B-P.
           DISPLAY M.
           GOBACK.
       END PROGRAM C5C060.
       END PROGRAM C5C059.
