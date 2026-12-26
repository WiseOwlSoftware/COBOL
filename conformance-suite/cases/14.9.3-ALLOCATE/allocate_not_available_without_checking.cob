      *>--- conformance-case
      *> id: allocate_not_available_without_checking
      *> rules: [GR-14.9.3.4-5, 2014-GR-14.9.3.3-5, 2002-GR-14.8.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.4 GR5: "If the specified amount of storage is not
      *> available for allocation: a) if the RETURNING phrase is
      *> specified, the data item referenced by data-name-2 is set to
      *> the predefined address NULL". No machine has 10 to the power
      *> of 30 bytes. Checking for EC-STORAGE-NOT-AVAIL is not enabled,
      *> which is the default (§2023:14.6.13.1.1). The condition is
      *> nonfatal, so execution continues, and item a) does not depend
      *> on it. P held an address before.
      *> Fails if P is set to NULL only where the exception condition
      *> is raised, or if the program ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCNAU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       01 N PIC 9(31) VALUE 1000000000000000000000000000000.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF W
           IF P = NULL DISPLAY "NULL BEFORE" END-IF
           ALLOCATE N CHARACTERS RETURNING P
           IF P = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
