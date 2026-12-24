      *>--- conformance-case
      *> id: cancel_of_variable_length_items_2023
      *> rules: [GR-8.5.1.11.3-4, GR-8.5.1.11.3-p4]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.11.3: the resources of a variable-length item may
      *> be freed when "the program containing the data item is a
      *> called program and a CANCEL is executed referring to it", and
      *> "The actual time when the resources used by a variable-length
      *> data item are freed is implementor-defined." So nothing that
      *> the program shows may depend on the time: the items of another
      *> program with the same descriptions, which is not cancelled,
      *> keep their values, and the cancelled program finds its items
      *> in the initial state (§2023:8.6.4), at whatever time their
      *> resources are freed. The CANCEL is done five times, and the
      *> items take new values after each.
      *> Fails if CANCEL frees the resources of an item still in use,
      *> or leaves an item of the cancelled program with its old value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "S" TO M
           CALL "C8BCAN2" USING M
           PERFORM 5 TIMES
               CALL "C8BCAN1"
               CANCEL "C8BCAN1"
           END-PERFORM
           MOVE "N" TO M
           CALL "C8BCAN2" USING M
           STOP RUN.
       END PROGRAM C8BCAN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCAN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X(3) OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
       01  D PIC X DYNAMIC LENGTH.
       01  C PIC 9(3).
       01  L PIC 9(3).
       01  CE PIC ZZ9.
       01  LE PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CAP TO C
           MOVE C TO CE
           MOVE FUNCTION LENGTH (D) TO L
           MOVE L TO LE
           DISPLAY "CANCELLED" CE LE
           MOVE "one" TO E (1)
           MOVE "old" TO E (40)
           MOVE "a long value of the item" TO D
           GOBACK.
       END PROGRAM C8BCAN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCAN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X(3) OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
       01  D PIC X DYNAMIC LENGTH VALUE "first".
       01  C PIC 9(3).
       01  CE PIC ZZ9.
       LINKAGE SECTION.
       01  M PIC X.
       PROCEDURE DIVISION USING M.
       MAIN-P.
           IF M = "S"
               MOVE "six" TO E (6)
               MOVE "kept" TO D
           END-IF
           MOVE CAP TO C
           MOVE C TO CE
           DISPLAY "KEPT" CE " " E (6) " " D
           GOBACK.
       END PROGRAM C8BCAN2.
