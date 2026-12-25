      *>--- conformance-case
      *> id: set_capacity_by_and_to_zero
      *> rules: [GR-14.9.39.4-29, 2014-GR-14.9.35.3-29,
      *>    2014-SR-14.9.35.2-30,
      *>    SR-14.9.39.3-30]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR29 (§2014:14.9.35.3 GR29): EC-BOUND-SUBSCRIPT
      *> is set to exist "If arithmetic-expression-4 does not evaluate
      *> to a nonnegative integer". Zero is one, so UP BY 0 and DOWN BY
      *> 0 leave the capacity 4, TO 0 makes it 0, the minimum of the
      *> table, and no exception condition exists. Fails if the test is
      *> for a positive integer: the capacity stays 4 after TO 0, and
      *> EXCEPTION-STATUS names the condition.
      *> §2023:14.9.39.3 SR30 (§2014:14.9.35.2 SR30): "Integer-1 shall
      *> be nonnegative". The last three SET statements write the
      *> literal 0, which is integer-1. Fails if a literal shall be
      *> positive: the program is refused.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAPZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 0 TO 9.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       B-P.
           DISPLAY "RAISED".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CAP TO 4
           SET CAP UP BY N
           PERFORM SHOW-CAP
           SET CAP DOWN BY N
           PERFORM SHOW-CAP
           SET CAP TO N
           PERFORM SHOW-CAP
           DISPLAY "LITERAL"
           SET CAP TO 4
           SET CAP UP BY 0
           PERFORM SHOW-CAP
           SET CAP DOWN BY 0
           PERFORM SHOW-CAP
           SET CAP TO 0
           PERFORM SHOW-CAP
           DISPLAY "[" FUNCTION EXCEPTION-STATUS "]"
           STOP RUN.
       SHOW-CAP.
           EVALUATE CAP
               WHEN 0 DISPLAY "CAPACITY 0"
               WHEN 4 DISPLAY "CAPACITY 4"
               WHEN OTHER DISPLAY "ANOTHER CAPACITY"
           END-EVALUATE.
