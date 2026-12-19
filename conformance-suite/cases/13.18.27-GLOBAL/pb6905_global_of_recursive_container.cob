      *>--- conformance-case
      *> id: pb6905_global_of_recursive_container
      *> rules: [GR-13.18.27.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6905 - ISO 2023 13.18.27.4 GR2: "A statement in a program
      *>   contained directly or indirectly within a program that
      *>   describes a global name may reference that name without
      *>   describing it again."
      *>   cite.py --check 13.18.27.4 "A statement in a program contained
      *>     directly or indirectly within a program that describes a
      *>     global name may reference that name without describing it
      *>     again." -> OK  13.18.27.4 GR2
      *> The container is RECURSIVE (2002 and later), so its working-storage
      *> is static (13.5.4 GR1) and its cell-backed items are static
      *> members. G-X is passed BY REFERENCE (cell-backed) and G-B is
      *> BASED (cell-backed through its address); the contained programs
      *> reference both. Each used to be refused by the generated C#
      *> (CS0176) although the same program without RECURSIVE compiled.
      *> DERIVATION: G-X starts 7; INNERP adds 1 through the BY REFERENCE
      *> argument, so 0008; INNER2 DISPLAYs G-X -> 0008. G-B is allocated
      *> INITIALIZED (numeric zero), the container moves 5 to it, INNERB
      *> DISPLAYs it -> 0005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905OUT RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-X PIC 9(4) GLOBAL VALUE 7.
       01 G-B PIC 9(4) GLOBAL BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6905INP" USING G-X
           CALL "PB6905IN2"
           ALLOCATE G-B INITIALIZED
           MOVE 5 TO G-B
           CALL "PB6905INB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905INP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       P-PARA.
           ADD 1 TO N
           GOBACK.
       END PROGRAM PB6905INP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905IN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-X-E PIC ZZZ9.
       PROCEDURE DIVISION.
       Q-PARA.
           MOVE G-X TO G-X-E
           DISPLAY G-X-E.
       END PROGRAM PB6905IN2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905INB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
       B-PARA.
           MOVE G-B TO G-B-E
           DISPLAY G-B-E.
       END PROGRAM PB6905INB.
       END PROGRAM PB6905OUT.
