      *>--- conformance-case
      *> id: based_entry_of_the_local_storage_section
      *> rules: [GR-8.6.5-p1, GR-8.6.5-p3, 2014-GR-8.6.4-p1,
      *>    2014-GR-8.6.4-p3, 2002-GR-8.6.4-p1, 2002-GR-8.6.4-p3,
      *>    2002-SR-13.14.2-15, 2014-SR-13.16.2-16, SR-13.16.3-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.5, §2014:8.6.4, §2002:8.6.4: a based entry may
      *> stand in the local-storage section. It is not associated
      *> with a data item at first; the address of a data item, or an
      *> ALLOCATE statement, associates it. The association ends with
      *> the life of the items of that section, which is the
      *> activation.
      *> So each activation of BASLS2 finds B unassociated, B then
      *> names W, and B then names storage of its own, so that W
      *> keeps what it had.
      *> Fails if B keeps its address from one activation to the
      *> next: the second activation displays ASSOCIATED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASLS1.
       PROCEDURE DIVISION.
       P1.
           CALL "BASLS2"
           CALL "BASLS2"
           STOP RUN.
       END PROGRAM BASLS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASLS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       01  Q USAGE POINTER.
       LOCAL-STORAGE SECTION.
       01  B PIC X(4) BASED.
       PROCEDURE DIVISION.
       P2.
           IF ADDRESS OF B = NULL
               DISPLAY "UNASSOCIATED"
           ELSE
               DISPLAY "ASSOCIATED"
           END-IF
           SET ADDRESS OF B TO ADDRESS OF W
           DISPLAY "SET      " B
           MOVE "WXYZ" TO B
           DISPLAY "W        " W
           ALLOCATE B RETURNING Q
           MOVE "HEAP" TO B
           DISPLAY "ALLOCATE " B
           DISPLAY "W        " W
           FREE Q
           GOBACK.
       END PROGRAM BASLS2.
