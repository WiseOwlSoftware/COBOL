      *>--- conformance-case
      *> id: w85_pb7035_when_compiled_contained_program
      *> rules: [1989-RV-A.2.46.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): §1989:A.2.46.3 RV2 "The
      *> returned value is the date and time of compilation of the
      *> source program that contains this function. If the program
      *> is a contained program, the returned value is the
      *> compilation date and time associated with the separately
      *> compiled program in which it is contained."
      *> INNER is contained in OUTER, which is the one separately
      *> compiled program: both name FUNCTION WHEN-COMPILED and the
      *> two values are one instant. The compilation precedes the
      *> run, so the instant is not later than the CURRENT-DATE read
      *> at the start of the run (positions 1 to 14, the date and the
      *> time to the second, in the one local time both read).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WC-OUTER PIC X(21).
       01  WC-INNER PIC X(21).
       01  NOW-TEXT PIC X(21).
       01  WC-N PIC 9(14).
       01  NOW-N PIC 9(14).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION CURRENT-DATE TO NOW-TEXT.
           MOVE FUNCTION WHEN-COMPILED TO WC-OUTER.
           CALL "INNER" USING WC-INNER.
           IF WC-INNER = WC-OUTER
               DISPLAY "CONTAINED SAME AS CONTAINING"
           ELSE
               DISPLAY "CONTAINED DIFFERS".
           MOVE WC-OUTER (1:14) TO WC-N.
           MOVE NOW-TEXT (1:14) TO NOW-N.
           IF WC-N NOT > NOW-N
               DISPLAY "COMPILED NOT AFTER RUN"
           ELSE
               DISPLAY "COMPILED AFTER RUN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       LINKAGE SECTION.
       01  WC-INNER PIC X(21).
       PROCEDURE DIVISION USING WC-INNER.
       P1.
           MOVE FUNCTION WHEN-COMPILED TO WC-INNER.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
