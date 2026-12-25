      *>--- conformance-case
      *> id: g2-external-name-not-unique-control
      *> rules: [2002-SR-13.16.20.2-2, 2014-SR-13.18.22.2-2,
      *>    SR-13.18.22.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-external-name-not-unique: the same program
      *> with the violation removed (the AS literal of G2-A is the
      *> externalized name of no other entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT09C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2-A PIC X(4) IS EXTERNAL AS "G2-A2".
       01  G2-B PIC X(4) IS EXTERNAL.
       01  G2-C PIC X(4) IS EXTERNAL AS "G2-OTHER".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
