      *>--- conformance-case
      *> id: cd_output_table_two_index_names
      *> rules: [1985-FMT-XIV.2.2.2, 2002-FMT-A.1.2.1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> Format 2 of the communication description entry prints
      *> "INDEXED BY {index-name-1} ..." after the DESTINATION TABLE
      *> OCCURS clause (§1985:XIV.2.2.2, §2002:A.1.2.1), so the phrase
      *> may name more than one index. The CD entry names two, and
      *> each is an index of the table with a value of its own.
      *> Expected: the three error keys are stored as A, B and C, the
      *> three destinations as D-1, D-2 and D-3. OD-I1 stays at 1.
      *> OD-I2 is set to 3, which shows C and D-3, and then down by 1,
      *> which shows B and D-2. A compiler that defines the first
      *> index-name alone refuses OD-I2; one that makes the second a
      *> synonym of the first shows C, and then B, for OD-I1 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTWOIDX.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  OD FOR OUTPUT
           DESTINATION TABLE OCCURS 3 TIMES
               INDEXED BY OD-I1 OD-I2
           ERROR KEY IS OD-ERR
           SYMBOLIC DESTINATION IS OD-DEST.
       PROCEDURE DIVISION.
       P1.
           MOVE "A" TO OD-ERR (1).
           MOVE "B" TO OD-ERR (2).
           MOVE "C" TO OD-ERR (3).
           MOVE "D-1" TO OD-DEST (1).
           MOVE "D-2" TO OD-DEST (2).
           MOVE "D-3" TO OD-DEST (3).
           SET OD-I1 TO 1.
           SET OD-I2 TO 3.
           PERFORM SHOW-P.
           SET OD-I2 DOWN BY 1.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           DISPLAY "FIRST " OD-ERR (OD-I1) " " OD-DEST (OD-I1) (1:3)
               " SECOND " OD-ERR (OD-I2) " " OD-DEST (OD-I2) (1:3).
