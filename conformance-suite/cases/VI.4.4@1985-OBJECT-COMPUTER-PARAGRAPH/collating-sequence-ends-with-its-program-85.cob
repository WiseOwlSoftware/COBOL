      *>--- conformance-case
      *> id: collating-sequence-ends-with-its-program-85
      *> rules: [1985-GR-VI.4.4.4-2, 1985-GR-XVI.2.2.4-1,
      *>    1985-GR-VI.4.4.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR2: "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the program in which they are explicitly or
      *> implicitly specified and to any program contained within that
      *> program."
      *> SEQONE names the sequence EQ, in which "A" and "B" have the
      *> same position, so its comparison is equal, and so is the one
      *> of SEQIN, which it contains. SEQTWO stands after END PROGRAM
      *> SEQONE, is contained in no program and has no OBJECT-COMPUTER
      *> paragraph: it compares under the native sequence, where "A"
      *> and "B" are two characters.
      *> Fails if the sequence of the first program stays in force for
      *> the next program of the source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS EQ.
       SPECIAL-NAMES.
           ALPHABET EQ IS "A" ALSO "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       M.
           IF X = "B" DISPLAY "SEQONE EQUAL"
           ELSE DISPLAY "SEQONE NOT EQUAL".
           CALL "SEQIN".
           CALL "SEQTWO".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       M.
           IF X = "B" DISPLAY "SEQIN EQUAL"
           ELSE DISPLAY "SEQIN NOT EQUAL".
           EXIT PROGRAM.
       END PROGRAM SEQIN.
       END PROGRAM SEQONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       M.
           IF X = "B" DISPLAY "SEQTWO EQUAL"
           ELSE DISPLAY "SEQTWO NOT EQUAL".
           EXIT PROGRAM.
       END PROGRAM SEQTWO.
