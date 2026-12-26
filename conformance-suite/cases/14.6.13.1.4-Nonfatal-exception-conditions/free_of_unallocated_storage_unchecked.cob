      *>--- conformance-case
      *> id: free_of_unallocated_storage_unchecked
      *> rules: [GR-14.6.13.1.4-p1, 2014-GR-14.6.12.1.3-p1,
      *>    2002-GR-14.5.12.1.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.3 p1 (§2014:14.6.12.1.3 p1), a nonfatal
      *> condition whose checking is not enabled: "If there are no
      *> specific rules, the exception condition is ignored and
      *> processing is as if the exception condition was not set to
      *> exist." §2023:14.6.13.1.4 p1: "execution continues as if the
      *> exception did not occur unless there are one or more specific
      *> rules".
      *> R has the address of an item of the working storage, which no
      *> ALLOCATE statement obtained, so FREE sets the nonfatal
      *> EC-STORAGE-NOT-ALLOC to exist (§2002:14.8.14.3 GR1c), and the
      *> statement has no rule for what follows. No TURN directive
      *> enables the checking: the procedure for the condition does not
      *> run and the next statement does. W keeps its value.
      *> Fails if the run unit ends at the FREE, or if the procedure
      *> runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREENCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "KEPT".
       01  R USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-ALLOC.
       D-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET R TO ADDRESS OF W
           DISPLAY "BEFORE"
           FREE R
           DISPLAY "AFTER " W
           STOP RUN.
