      *>--- conformance-case
      *> id: allocate_initialized_storage_used_before
      *> rules: [GR-14.9.3.4-6, 2014-GR-14.9.3.3-6, 2002-GR-14.8.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.4 GR6: "If both the INITIALIZED phrase and
      *> arithmetic-expression-1 are specified, all bytes of the
      *> allocated storage are initialized to binary zeros."
      *> Storage fresh from the operating system often holds zeros
      *> anyway. So a block is allocated, filled with A and released
      *> ten times; then ten of the same size are allocated with the
      *> phrase and kept. A storage manager serves the first of them
      *> from the storage released. Fails if the INITIALIZED phrase is
      *> ignored and a block still holds an A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCUSED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 I PIC 99.
       01 BAD PIC 99 VALUE 0.
       01 BAD-E PIC Z9.
       01 AREA-1 PIC X(64) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
               ALLOCATE 64 CHARACTERS RETURNING P
               SET ADDRESS OF AREA-1 TO P
               MOVE ALL "A" TO AREA-1
               FREE P
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
               ALLOCATE 64 CHARACTERS INITIALIZED RETURNING P
               SET ADDRESS OF AREA-1 TO P
               IF AREA-1 NOT = ALL X"00"
                   ADD 1 TO BAD
               END-IF
           END-PERFORM
           MOVE BAD TO BAD-E
           DISPLAY "BLOCKS NOT ZERO " BAD-E
           STOP RUN.
