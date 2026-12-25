      *>--- conformance-case
      *> id: pb7029-occurs-clause-forms-85
      *> rules: [1985-FMT-VI.5.8.2, 2014-FMT-13.18.38.1, FMT-13.18.38.2,
      *>    2002-FMT-13.16.36.1, 1985-FMT-VI.5.3.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.2 (THE OCCURS CLAUSE), format 1, OCCURS integer-2 TIMES [{ASCENDING|DESCENDING}
      *> KEY IS {data-name-2} ...] ... [INDEXED BY {index-name-1} ...], and format 2, OCCURS integer-1 TO
      *> integer-2 TIMES DEPENDING ON data-name-1 with the same KEY and INDEXED phrases; TIMES, KEY, IS,
      *> ON and BY are optional words. T1 is format 1 written without TIMES, KEY and BY; T2 is format 2
      *> written without ON and BY, with one ASCENDING phrase of two key names, one DESCENDING phrase and
      *> two index-names. §1985:VI.5.8.4 GR (the keys order the table): T1 holds 1 2 3 ascending; T2's
      *> rows are (1,1,9) (2,1,8) (3,2,7) by K2A K2B ascending and K2C descending.
      *> Expected: SEARCH ALL finds the row whose T1 key is 3 at 3 ("T1 AT 3"), and the T2 row whose K2A is
      *> 2 and K2B is 1 at 2 ("T2 AT 2"); with N2 reduced to 1 the same search takes the AT END path
      *> ("T2 NOT FOUND").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCFORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  POS PIC 9.
       01  N2 PIC 9 VALUE 3.
       01  TB1.
           05  T1 OCCURS 3 ASCENDING K1 INDEXED I1.
               10  K1 PIC 9.
       01  TB2.
           05  T2 OCCURS 1 TO 3 TIMES DEPENDING N2
                   ASCENDING KEY IS K2A K2B DESCENDING K2C
                   INDEXED I2 I3.
               10  K2A PIC 9.
               10  K2B PIC 9.
               10  K2C PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO K1 (1). MOVE 2 TO K1 (2). MOVE 3 TO K1 (3).
           SEARCH ALL T1
               AT END DISPLAY "T1 NOT FOUND"
               WHEN K1 (I1) = 3
                   SET POS TO I1
                   IF POS = 3
                       DISPLAY "T1 AT 3"
                   ELSE
                       DISPLAY "T1 AT ?"
                   END-IF.
           MOVE 1 TO K2A (1). MOVE 1 TO K2B (1). MOVE 9 TO K2C (1).
           MOVE 2 TO K2A (2). MOVE 1 TO K2B (2). MOVE 8 TO K2C (2).
           MOVE 3 TO K2A (3). MOVE 2 TO K2B (3). MOVE 7 TO K2C (3).
           SEARCH ALL T2
               AT END DISPLAY "T2 NOT FOUND"
               WHEN K2A (I2) = 2 AND K2B (I2) = 1
                   SET POS TO I2
                   IF POS = 2
                       DISPLAY "T2 AT 2"
                   ELSE
                       DISPLAY "T2 AT ?"
                   END-IF.
           MOVE 1 TO N2.
           SEARCH ALL T2
               AT END DISPLAY "T2 NOT FOUND"
               WHEN K2A (I2) = 2 AND K2B (I2) = 1
                   DISPLAY "T2 FOUND".
           STOP RUN.
