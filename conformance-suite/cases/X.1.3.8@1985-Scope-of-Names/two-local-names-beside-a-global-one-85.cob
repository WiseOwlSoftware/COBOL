      *>--- conformance-case
      *> id: two-local-names-beside-a-global-one-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> flag: {kind: syntax, at: [85], why: "the reference and the
      *>    data description entries of the two programs decide it"}
      *> control: two-local-names-beside-a-global-one-85-control
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8.2 GR3: "If more than one object is identified, no
      *> more than one of them can have a name local to program B."
      *> The contained program describes X twice, in G1 and in G2, and
      *> the containing program has a global X. The marked reference has
      *> no qualifier: three objects are identified, two of them local.
      *> A compiler that takes the first X of the contained program, or
      *> the global one because the local ones are ambiguous, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21XFO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X IS GLOBAL PIC X VALUE "O".
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "M21XFI".
           DISPLAY "OUTER " X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21XFI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X PIC X VALUE "1".
       01  G2.
           05  X PIC X VALUE "2".
       PROCEDURE DIVISION.
       INNER-P.
<<         MOVE "A" TO X.
           DISPLAY "INNER " G1 G2.
           EXIT PROGRAM.
       END PROGRAM M21XFI.
       END PROGRAM M21XFO.
