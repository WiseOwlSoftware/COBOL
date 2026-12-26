      *>--- conformance-case
      *> id: read-implied-record-into-an-object-reference-group
      *> rules: [SR-14.9.30.3-2, GR-14.9.30.4-6, DOC-A.1-214]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> P has no record description entry, so a READ INTO moves its
      *> record as an alphanumeric group item (§2023:14.9.30.4 GR6).
      *> The storage of an object reference is the implementor's
      *> (§2023:13.18.60.4 GR22a), and no characters of a record
      *> identify an object here (docs/conformance, DOC-A.1-214), so
      *> the statement is refused with COBOL1533, never run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RIROBJ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "RIROBJ.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  P RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  TP IS TYPEDEF STRONG.
           05 K PIC X(2).
           05 R USAGE OBJECT REFERENCE.
       01  W TYPE TP.
       PROCEDURE DIVISION.
       P1.
           OPEN INPUT P.
           READ P INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY K OF W.
           CLOSE P.
           STOP RUN.
