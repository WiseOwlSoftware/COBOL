      *>--- conformance-case
      *> id: r85-set-several-receivers-from-one-item
      *> rules: [1985-GR-VI.6.23.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.4 GR3d: "The process is repeated for each
      *> recurrence of index-name-1 or identifier-1, if specified. Each
      *> time, the value of index-name-2 or the data item referenced by
      *> identifier-2 is used as it was at the beginning of the
      *> execution of the statement."
      *> VE (IX) is 3 at the beginning, when IX is 1, and VE (3) is 1.
      *> IX becomes 3, and IY becomes 3 too and not 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  VX PIC X(5) VALUE "35111".
       01  VT REDEFINES VX.
           05  VE PIC 9 OCCURS 5 TIMES INDEXED BY IX IY.
       01  G.
           05  A PIC 9.
           05  B PIC 9.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 1.
           SET IX IY TO VE (IX).
           SET A TO IX.
           SET B TO IY.
           DISPLAY G.
           STOP RUN.
