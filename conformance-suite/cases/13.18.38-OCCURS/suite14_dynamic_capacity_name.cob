      *>--- conformance-case
      *> id: suite14_dynamic_capacity_name
      *> rules: [SR-13.18.38.3-29, 2014-SR-13.18.38.2-29,
      *>    SR-13.18.38.3-31, 2014-SR-13.18.38.2-31]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR29: "The implementor shall specify a
      *> maximum permissible value for integer-4 and integer-5. Their
      *> values shall not exceed this maximum value." FROM 0 TO 1 are
      *> the smallest values SR28 lets the two integers have
      *> ("Integer-4 shall be nonnegative and integer-5, if both are
      *> present, shall be greater than integer-4"), so no maximum of
      *> an implementation that has the format lies below them.
      *> §2014:13.18.38.2 SR31: "Data-name-3 shall not be subscripted."
      *> CAP-T and CAP-U are written without a subscript, in the
      *> CAPACITY phrase and in each statement, although each names a
      *> property of a table.
      *> T starts at its minimum capacity, 0; storing T (1) creates
      *> that occurrence, 1 (§2014:8.5.1.6.3.2). U starts at 1; SET
      *> CAP-U TO 2 makes it 2, and SET CAP-U DOWN BY 1 makes it 1
      *> again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DYNCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T OCCURS DYNAMIC CAPACITY IN CAP-T FROM 0 TO 1
               PIC X.
       01  G2.
           05  U OCCURS DYNAMIC CAPACITY IN CAP-U FROM 1 TO 2
               PIC X.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CAP-T TO E
           DISPLAY "T" E
           MOVE "A" TO T (1)
           MOVE CAP-T TO E
           DISPLAY "T" E " " T (1)
           MOVE CAP-U TO E
           DISPLAY "U" E
           SET CAP-U TO 2
           MOVE CAP-U TO E
           DISPLAY "U" E
           SET CAP-U DOWN BY 1
           IF CAP-U = 1
               DISPLAY "U BACK TO 1"
           ELSE
               DISPLAY "U NOT 1"
           END-IF
           STOP RUN.
