      *>--- conformance-case
      *> id: r02_string_pointer_not_above_zero
      *> rules: [2002-GR-14.8.39.3-4, 2014-GR-14.9.39.3-4,
      *>    GR-14.9.43.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.39.3 GR4: "If the POINTER phrase is specified, the
      *> data item referenced by identifier-4 shall have a value
      *> greater than zero at the start of execution of the STRING
      *> statement."
      *> A value of zero and a value of minus one are each met before
      *> the first character is moved, so GR8 applies: no data is
      *> transferred, the EC-OVERFLOW-STRING exception condition exists
      *> and the ON OVERFLOW phrase runs. The receiving item and the
      *> pointer keep their values. The value one, the least legal one,
      *> transfers both characters and leaves the pointer at three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O PIC X(6) VALUE "------".
       01  P PIC S99.
       PROCEDURE DIVISION.
       M.
           MOVE 0 TO P.
           PERFORM ONE-STRING.
           IF P = 0 DISPLAY "POINTER 0 KEPT".
           MOVE -1 TO P.
           PERFORM ONE-STRING.
           IF P = -1 DISPLAY "POINTER -1 KEPT".
           MOVE 1 TO P.
           PERFORM ONE-STRING.
           IF P = 3 DISPLAY "POINTER 3".
           STOP RUN.
       ONE-STRING.
           STRING "AB" DELIMITED BY SIZE INTO O WITH POINTER P
               ON OVERFLOW DISPLAY "OVERFLOW " O
               NOT ON OVERFLOW DISPLAY "STORED   " O
           END-STRING.
