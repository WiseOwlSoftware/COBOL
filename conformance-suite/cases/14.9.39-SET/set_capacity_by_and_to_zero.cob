      *>--- conformance-case
      *> id: set_capacity_by_and_to_zero
      *> rules: [SR-14.9.39.3-30, 2014-SR-14.9.35.2-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR30 (§2014:14.9.35.2 SR30): "Integer-1 shall
      *> be nonnegative and, if TO is specified, integer-1 shall be not
      *> less than the minimum capacity". Zero is nonnegative, and the
      *> minimum capacity of the table is zero, so zero is allowed
      *> after UP BY, DOWN BY and TO. The capacity stays 3 twice and
      *> becomes 0. Fails if the integer must be greater than zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAP0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 0 TO 9.
       01 C-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET C TO 3
           SET C UP BY 0
           MOVE C TO C-E
           DISPLAY "UP " C-E
           SET C DOWN BY 0
           MOVE C TO C-E
           DISPLAY "DOWN " C-E
           SET C TO 0
           MOVE C TO C-E
           DISPLAY "TO " C-E
           STOP RUN.
