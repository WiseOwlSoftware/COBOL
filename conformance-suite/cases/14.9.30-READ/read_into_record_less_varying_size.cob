      *>--- conformance-case
      *> id: read_into_record_less_varying_size
      *> rules: [2002-GR-14.8.29.3-5, 2014-GR-14.9.29.3-6,
      *>    GR-14.9.30.4-6, 2002-SR-13.16.41.2-1, 2014-SR-13.18.43.2-1,
      *>    SR-13.18.43.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR5, §2014:14.9.29.3 GR6 and §2023:14.9.30.4
      *> GR6 stand under ALL FORMATS: with no record description entry
      *> a READ statement with the INTO phrase "proceeds as though
      *> there were one record description entry describing an
      *> alphanumeric group item of the maximum size established by the
      *> RECORD clause." The files S and L have the RECORD clause 2 TO
      *> 6 and no record description. The record has 6 characters, W
      *> has 8: W receives the six and two spaces, from the sequential
      *> READ of S and from the random READ of L. A compiler that takes
      *> the minimum moves two characters, and one that has no sending
      *> item for the random READ moves none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RLV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "A3RLVS.DAT".
           SELECT S ASSIGN TO "A3RLVS.DAT".
           SELECT LW ASSIGN TO "A3RLVL.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT L ASSIGN TO "A3RLVL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  SW RECORD CONTAINS 2 TO 6 CHARACTERS.
       01  SW2 PIC X(2).
       01  SW6 PIC X(6).
       FD  S RECORD CONTAINS 2 TO 6 CHARACTERS.
       FD  LW RECORD CONTAINS 2 TO 6 CHARACTERS.
       01  LW2 PIC X(2).
       01  LW6 PIC X(6).
       FD  L RECORD CONTAINS 2 TO 6 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  RK PIC 9 VALUE 1.
       01  W PIC X(8).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SW LW
           MOVE "ABCDEF" TO SW6
           WRITE SW6
           MOVE "GHIJKL" TO LW6
           WRITE LW6
           CLOSE SW LW
           OPEN INPUT S L
           MOVE ALL "Z" TO W
           READ S INTO W AT END DISPLAY "NONE" END-READ
           DISPLAY "SEQUENTIAL (" W ")"
           MOVE ALL "Z" TO W
           READ L INTO W INVALID KEY DISPLAY "NONE" END-READ
           DISPLAY "RANDOM (" W ")"
           CLOSE S L
           STOP RUN.
