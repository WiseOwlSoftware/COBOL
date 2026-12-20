      *>--- conformance-case
      *> id: pb7375-block-contains-inverted-85
      *> rules: [1985-GR-VII.3.3.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7375. §1985:VII.3.3.3 GR4: "If integer-1 and
      *> integer-2 are both specified, they refer to the minimum and
      *> maximum size of the physical record, respectively." COBOL-85
      *> orders the pair by no syntax rule (equal bounds are legal
      *> there), but 10 TO 5 names a
      *> minimum of 10 above a maximum of 5, a size no physical record
      *> has. Refused (COBOL2009, citing GR4); the leg fails if the
      *> inverted pair compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7375BI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOTE-FILE ASSIGN TO "P7375BI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  NOTE-FILE
           BLOCK CONTAINS 10 TO 5 RECORDS.
       01  NOTE-RECORD     PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
