      *>--- conformance-case
      *> id: GR-8_5_1_9_6-1-when-phrase
      *> rules: [GR-8.5.1.9.6-1]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.6 GR1: when checking "results in the execution of
      *> a declarative procedure or a procedure in a WHEN phrase of a
      *> PERFORM statement that executes a RESUME statement with the
      *> NEXT STATEMENT phrase, the operation shall be allowed to
      *> continue, thus exceeding the receiving table's specified
      *> expected capacity."
      *> Derivation: the MOVE to E (5) exceeds the expected capacity 2,
      *> so the WHEN phrase shows WHEN; RESUME goes on with the
      *> statement after the MOVE, and the MOVE has made the capacity 5
      *> and has given E (5) its value.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVERWHEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 2.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               MOVE "Q" TO E (5)
               MOVE C TO C-E
               DISPLAY "CAPACITY" C-E " " E (5)
           WHEN EC-BOUND-OVERFLOW
               DISPLAY "WHEN"
               RESUME AT NEXT STATEMENT
           END-PERFORM
           STOP RUN.
