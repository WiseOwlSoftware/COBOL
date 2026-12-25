      *>--- conformance-case
      *> id: pb919_index_name_qualified
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1, SR-8.4.2.2.3-3,
      *>    SR-8.4.2.2.3-6, FMT-8.4.2.2.2, 2014-SR-8.4.1.1.2-6,
      *>    2014-FMT-8.4.1.1.1, 2014-SR-8.4.1.1-1, 2014-SR-8.4.1.1.2-3,
      *>    SR-8.4.2.3.3-4, 2014-SR-8.4.1.2.2-4, 2002-SR-8.4.1.2.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A qualified index-name is a COBOL-2002 relaxation (2002 Annex F.2 item 108, kb/Work PB4305), so the
      *> test runs from 2002.
      *> ISO/IEC 1989:2023 §2023:8.4.2.2.3 SR1 and SR6 for INDEX-NAMES (kb/Work PB919).
      *>   SR1: "For each non unique user-defined name that is explicitly referenced, uniqueness shall be
      *>   established through a sequence of qualifiers that precludes any ambiguity of reference."
      *>   SR6: "The qualification of an index-name may include the name of the table with which the
      *>   index-name is associated, as well as any name by which that table may be qualified."
      *>   SR3: "The words IN and OF are equivalent."
      *> TA and TB each declare INDEXED BY IX, so every IX below is qualified - through its table (IX OF EA),
      *> through the table's record (IX OF TA), or with IN. Each declaration owns its OWN index (§2023:14.9.39.4
      *> GR1 associates an index-name with the table whose INDEXED BY phrase names it), so setting one never
      *> moves the other. Before PB919 the two shared ONE cell, the qualified spellings were "not defined",
      *> and the bare IX compiled clean (the negative companion pb919-index-name-ambiguous).
      *> WHY EACH LINE CAN FAIL:
      *>   EA=      the first PERFORM stores each occurrence number into EA: 01 02 03.
      *>   EB=      the second stores W * 10 into EB: 10 20 30 40 - a shared cell would leave IX at 4
      *>            (one past TA's bound) before the loop and write nothing.
      *>   PICK=    SET IX OF EA TO 2, IX OF EB TO 4, JX TO 1 (JX is unique - no qualifier needed):
      *>            EA(2)=02, EB(4)=40, EB(1)=10. One cell would read EA(4) or EB(2).
      *>   DISTINCT the relation IX OF EA = 2 AND IX IN TB = 4 is true only with two cells.
      *>   FOUND=   SEARCH EB VARYING IX OF EB from 1 stops at EB(3)=30.
      *>   UP=      SET IX OF TA UP BY 1 moves EA's index 2 -> 3: EA(3)=03; EB's index stays 3 (FOUND).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W57PB919.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 EA PIC 9(2) OCCURS 3 INDEXED BY IX.
       01 TB.
          05 EB PIC 9(2) OCCURS 4 INDEXED BY IX JX.
       01 W  PIC 9(2).
       01  EA-E1 PIC Z9.
       01  EA-E2 PIC Z9.
       01  EA-E3 PIC Z9.
       01  EB-E1 PIC Z9.
       01  EB-E2 PIC Z9.
       01  EB-E3 PIC Z9.
       01  EB-E4 PIC Z9.
       01  EA-E4 PIC Z9.
       01  EB-E5 PIC Z9.
       01  EB-E6 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING IX OF TA FROM 1 BY 1 UNTIL IX OF TA > 3
               SET EA (IX OF EA) TO IX OF EA
           END-PERFORM
           PERFORM VARYING IX IN TB FROM 1 BY 1 UNTIL IX IN TB > 4
               SET W TO IX OF EB
               COMPUTE EB (IX OF EB) = W * 10
           END-PERFORM
           MOVE EA (1) TO EA-E1
           MOVE EA (2) TO EA-E2
           MOVE EA (3) TO EA-E3
           DISPLAY "EA=" EA-E1 " " EA-E2 " " EA-E3
           MOVE EB (1) TO EB-E1
           MOVE EB (2) TO EB-E2
           MOVE EB (3) TO EB-E3
           MOVE EB (4) TO EB-E4
           DISPLAY "EB=" EB-E1 " " EB-E2 " " EB-E3 " " EB-E4
           SET IX OF EA TO 2
           SET IX OF EB TO 4
           SET JX TO 1
           MOVE EA (IX OF EA) TO EA-E4
           MOVE EB (IX OF EB) TO EB-E5
           MOVE EB (JX) TO EB-E6
           DISPLAY "PICK=" EA-E4 " " EB-E5 " " EB-E6
           IF IX OF EA = 2 AND IX IN TB = 4
               DISPLAY "DISTINCT"
           END-IF
           SET IX OF EB TO 1
           SEARCH EB VARYING IX OF EB
               AT END DISPLAY "NONE"
               WHEN EB (IX OF EB) = 30
               MOVE EB (IX OF EB) TO EB-E5
               DISPLAY "FOUND=" EB-E5
           END-SEARCH
           SET IX OF TA UP BY 1
           MOVE EA (IX OF EA) TO EA-E4
           DISPLAY "UP=" EA-E4
           STOP RUN.
