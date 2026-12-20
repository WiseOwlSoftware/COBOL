      *>--- conformance-case
      *> id: pb7029-redefines-file-and-communication-sections-85
      *> rules: [1985-SR-VI.5.10.3-3, 1985-SR-VI.5.10.3-4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.3 SR3, "This clause must not be used in level 01 entries in the File Section", and
      *> SR4, "This clause must not be used in level 01 entries in the Communication Section." The legal
      *> forms: in the File Section "Multiple level 01 entries subordinate to any given level indicator ...
      *> represent implicit redefinitions of the same area" (§1985:VI.5.3.4 GR3), so FR-A and FR-B below are
      *> described as two level 01 entries and neither names REDEFINES, while a level 05 entry of FR-B does redefine; the CD in the
      *> Communication Section describes its level 01 entries without REDEFINES.
      *> The program writes the six characters "ABCDEF" through FR-A, closes the file, reads the record
      *> back and shows FR-B's parts. Expected: FR-B1 "AB", FR-B2 "CDEF", FR-B3 (a level 05 redefinition
      *> of FR-B2 over its first three positions) "CDE"; the first READ's status is "00"; the second READ
      *> finds the end of the file, takes the AT END phrase ("AT-END") and leaves status "10"
      *> (§1985:VII.1.3.5 I-O status). The statuses after OPEN and WRITE come first: "00" and "00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FD-FILE ASSIGN TO "pb7029redef.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FD-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  FD-FILE.
       01  FR-A PIC X(6).
       01  FR-B.
           05  FR-B1 PIC X(2).
           05  FR-B2 PIC X(4).
           05  FR-B3 REDEFINES FR-B2 PIC X(3).
       WORKING-STORAGE SECTION.
       01  FD-STATUS PIC XX.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-REC1 PIC X(87).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FD-FILE.
           DISPLAY FD-STATUS.
           MOVE "ABCDEF" TO FR-A.
           WRITE FR-A.
           DISPLAY FD-STATUS.
           CLOSE FD-FILE.
           OPEN INPUT FD-FILE.
           READ FD-FILE
               AT END DISPLAY "UNEXPECTED END"
           END-READ.
           DISPLAY FR-B1.
           DISPLAY FR-B2.
           DISPLAY FR-B3.
           DISPLAY FD-STATUS.
           READ FD-FILE
               AT END DISPLAY "AT-END"
           END-READ.
           DISPLAY FD-STATUS.
           CLOSE FD-FILE.
           STOP RUN.
