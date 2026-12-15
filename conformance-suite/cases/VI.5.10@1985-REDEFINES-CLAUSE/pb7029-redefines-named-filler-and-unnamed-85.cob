      *>--- conformance-case
      *> id: pb7029-redefines-named-filler-and-unnamed-85
      *> rules: [1985-FMT-VI.5.10.2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.2 (THE REDEFINES CLAUSE), level-number { data-name-1 | FILLER } REDEFINES
      *> data-name-2, where the subject is a data-name, the key word FILLER, or (§1985:VI.5.5.2, the
      *> data-name or FILLER clause is optional) neither. R holds "ABCDEF". NAMED (a data-name), FILLER
      *> and an entry with neither each redefine A over the same positions; §1985:VI.5.10.4 GR1 and GR2:
      *> each covers the positions of A, so NAMED reads "ABC", and the unnamed and FILLER entries
      *> (reached through the group R) leave R unchanged. Expected: NAMED "ABC"; moving "XYZ" to NAMED
      *> changes the group R to "XYZDEF".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFNAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(6) VALUE "ABCDEF".
           05  NAMED REDEFINES A PIC X(3).
           05  FILLER REDEFINES A PIC X(2).
           05  REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "NAMED=" NAMED.
           MOVE "XYZ" TO NAMED.
           DISPLAY "R=" R.
           STOP RUN.
