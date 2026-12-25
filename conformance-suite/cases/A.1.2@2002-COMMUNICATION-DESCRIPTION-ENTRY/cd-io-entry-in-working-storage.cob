      *>--- conformance-case
      *> id: cd-io-entry-in-working-storage
      *> rules: [2002-SR-A.1.2.2-1, 1985-SR-XIV.2.2.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-io-record-required-refusal-control
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR1, under ALL FORMATS: "A CD entry shall appear
      *> only in the communication section." The marked CD entry is
      *> an input-output one and stands in the working-storage section.
      *> A compiler that checks the section of an input CD entry only
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDWQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     CD CIO FOR I-O.
       01 R1 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
