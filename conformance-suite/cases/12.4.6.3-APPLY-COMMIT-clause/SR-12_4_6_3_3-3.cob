      *>--- conformance-case
      *> id: SR-12_4_6_3_3-3
      *> rules: [SR-12.4.6.3.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR3: the items of the APPLY COMMIT clause are
      *> "different non-overlapping 01 or 77 level data-items in the
      *> linkage, working-storage and local-storage sections".
      *> The clause names an 01 and a 77 item of the working-storage
      *> section and an 01 item of the local-storage section. A COMMIT
      *> keeps the two values; the ROLLBACK after it gives the third item
      *> its value at the COMMIT.
      *> Fails if an item is refused, or if the ROLLBACK does not restore
      *> the local-storage item (NEW).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-A WS-B LS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(5) VALUE 'AAAAA'.
       77  WS-B                PIC 9(3) VALUE 7.
       01  WS-B-E PIC ZZ9.
       LOCAL-STORAGE SECTION.
       01  LS-C PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 'HELLO' TO WS-A
           ADD 5 TO WS-B
           COMMIT
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           MOVE "NEW" TO LS-C
           ROLLBACK
           DISPLAY LS-C
           STOP RUN.
