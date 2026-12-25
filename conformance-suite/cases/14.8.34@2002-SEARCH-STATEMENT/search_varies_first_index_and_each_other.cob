      *>--- conformance-case
      *> id: search_varies_first_index_and_each_other
      *> rules: [2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.34.3 GR1 (§2002:14.8.34.3 GR1 the same): "The
      *> SEARCH statement automatically varies the first or only index
      *> associated with identifier-1"; "Any subscripting specified in a
      *> WHEN phrase is evaluated each time the conditions in that WHEN
      *> phrase are evaluated"; "an additional index or data item may be
      *> varied".
      *> T has the indexes T1 and T2: C is its element 3. T1 is varied
      *> from 1 to 3, T2 stays at 5.
      *> In the second and the third SEARCH the other subscript of the
      *> WHEN phrase, the data item K or the index U1 of the table U,
      *> is varied too: from 2 with T1 from 1, and U is
      *> P Q R C E, so T and U agree first at T1 = 3 with U element 4.
      *> Fails if T2 is varied, if the subscript of U is evaluated
      *> once (AT END), or if K or U1 is not varied (AT END).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-ALL PIC X(5) VALUE "ABCDE".
       01  T-TAB REDEFINES T-ALL.
           05  T PIC X OCCURS 5 INDEXED BY T1 T2.
       01  U-ALL PIC X(5) VALUE "PQRCE".
       01  U-TAB REDEFINES U-ALL.
           05  U PIC X OCCURS 5 INDEXED BY U1.
       01  K PIC 9.
       01  N PIC 9.
       01  N1-E PIC Z9.
       01  N2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET T1 TO 1
           SET T2 TO 5
           SEARCH T
               AT END DISPLAY "AT END"
               WHEN T (T1) = "C" DISPLAY "FOUND"
           END-SEARCH
           PERFORM SHOW-T1
           SET N TO T2
           MOVE N TO N2-E
           DISPLAY "T2 " N2-E
           SET T1 TO 1
           MOVE 2 TO K
           SEARCH T VARYING K
               AT END DISPLAY "AT END"
               WHEN T (T1) = U (K) DISPLAY "FOUND"
           END-SEARCH
           PERFORM SHOW-T1
           MOVE K TO N2-E
           DISPLAY "K  " N2-E
           SET T1 TO 1
           SET U1 TO 2
           SEARCH T VARYING U1
               AT END DISPLAY "AT END"
               WHEN T (T1) = U (U1) DISPLAY "FOUND"
           END-SEARCH
           PERFORM SHOW-T1
           SET N TO U1
           MOVE N TO N2-E
           DISPLAY "U1 " N2-E
           STOP RUN.
       SHOW-T1.
           SET N TO T1
           MOVE N TO N1-E
           DISPLAY "T1 " N1-E.
