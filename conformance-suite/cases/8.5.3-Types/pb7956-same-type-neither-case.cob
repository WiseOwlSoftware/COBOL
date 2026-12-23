      *>--- conformance-case
      *> id: pb7956-same-type-neither-case
      *> rules: [GR-8.5.3.1-p5, 2002-GR-8.5.3-p5, 2014-GR-8.5.3-p5]
      *> source-format: fixed
      *>---
      *> kb/Work PB7956. The bound of "of the same type" (2002 and 2014
      *> 8.5.3, 2023 8.5.3.1). GA of OUT-T is no item with a TYPE clause
      *> of its own and starts at byte 0; GC is described with TYPE IN-T
      *> and starts at byte 4. They are not both described with TYPE
      *> clauses, and as subordinate items of OUT-T they start at two
      *> positions, so neither case holds and the MOVE is refused (2023
      *> 14.9.25.3 SR2; 2014 14.9.24.2 SR2; 2002 14.8.24.2 SR2). The
      *> conforming twin is pb7956_same_type_through_any_declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7956N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-T IS TYPEDEF STRONG.
           05  IX PIC X(4).
       01  OUT-T IS TYPEDEF STRONG.
           05  GA.
               10  GB TYPE IN-T.
           05  GC TYPE IN-T.
       01  R1 TYPE OUT-T.
       01  R2 TYPE OUT-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO IX OF GB OF R1.
           MOVE GA OF R1 TO GC OF R2.
           STOP RUN.
