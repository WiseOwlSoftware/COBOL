      *>--- conformance-case
      *> id: r85-initialize-group-in-order-of-definition
      *> rules: [1985-GR-VI.6.17.4-6, 1985-GR-VI.6.17.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.4 GR2: "all operations are performed as if a
      *> series of MOVE statements had been written". GR6: "where
      *> identifier-1 references a group item, affected elementary
      *> items are initialized in the sequence of their definition
      *> within the group."
      *> The series is MOVE TE (GA + 1) to GA, to GB and to GC. GA is
      *> 1, so GA becomes TE (2), 2; GB and GC then become TE (3), 3.
      *> In another order GB or GC would get the 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85IZOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  GA PIC 9 VALUE 1.
           05  GB PIC 9 VALUE 5.
           05  GC PIC 9 VALUE 7.
       01  TB PIC X(4) VALUE "1234".
       01  T REDEFINES TB.
           05  TE PIC 9 OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       P1.
           INITIALIZE G REPLACING NUMERIC DATA BY TE (GA + 1).
           DISPLAY G.
           STOP RUN.
