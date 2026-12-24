      *>--- conformance-case
      *> id: w85_pb7035_when_compiled_contained_program
      *> rules: [1989-RV-A.2.46.3-2]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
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
      *> two values are one instant. The test reads no clock beside
      *> it: no rule orders the compilation instant against a
      *> CURRENT-DATE read at run time in local time, which a clock
      *> set back between the compile and the run reverses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WC-OUTER PIC X(21).
       01  WC-INNER PIC X(21).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION WHEN-COMPILED TO WC-OUTER.
           CALL "INNER" USING WC-INNER.
           IF WC-INNER = WC-OUTER
               DISPLAY "CONTAINED SAME AS CONTAINING"
           ELSE
               DISPLAY "CONTAINED DIFFERS".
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
