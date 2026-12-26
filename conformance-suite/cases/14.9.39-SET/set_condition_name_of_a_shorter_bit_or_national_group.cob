      *>--- conformance-case
      *> id: set_condition_name_of_a_shorter_bit_or_national_group
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7, 2002-GR-14.8.35.3-5,
      *>    2002-GR-14.8.35.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 (TRUE) and GR7 (FALSE), §2014:14.9.35.3
      *> GR6 and GR7, §2002:14.8.35.3 GR5 and GR6: the literal goes in
      *> the conditional variable by the rules for the VALUE clause,
      *> "except that when the conditional variable is an alphanumeric
      *> group item, bit group item, or national group item to which a
      *> table is subordinate, its length is determined as specified in"
      *> the OCCURS clause, and "If the length of the conditional
      *> variable is zero, the SET statement leaves it unchanged."
      *> LN-G is a national group and LB-G a bit group of the called
      *> program, each with a table of 0 to 5 elements by a counter
      *> outside the group. They stand on W-N and W-B of the caller,
      *> whose five positions are looked at after the SET.
      *> Counter 2: "only that part of the table area that is specified
      *> by the value of the data item referenced by data-name-1" is
      *> used (§2023:13.18.38.4 GR8a): two positions of the literal are
      *> stored and three of W-N and W-B are as before. Counter 0: all
      *> five are as before. Counter 5: all five are the literal's.
      *> Before a SET TO TRUE the bits are those of the FALSE phrase,
      *> and before a SET TO FALSE those of the VALUE clause, so each
      *> bit that is stored shows.
      *> set-condition-name-of-a-group-of-no-occurrence is the same for
      *> an alphanumeric group.
      *> Fails if a SET stores the literal in a bit or national group at
      *> its maximum length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETBNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-N GROUP-USAGE IS NATIONAL.
           02  W-NE PIC N OCCURS 5 TIMES.
       01  W-B GROUP-USAGE IS BIT.
           02  W-BE PIC 1 OCCURS 5 TIMES.
       01  N PIC 9.
       01  P PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO N.
           MOVE "T" TO P.
           PERFORM CALL-P.
           IF W-N = N"UVWXY" DISPLAY "5 TRUE  NATIONAL"
           ELSE DISPLAY "5 TRUE  WRONG NATIONAL".
           IF W-B = B"10110" DISPLAY "5 TRUE  BIT"
           ELSE DISPLAY "5 TRUE  WRONG BIT".
           MOVE 5 TO N.
           MOVE "F" TO P.
           PERFORM CALL-P.
           IF W-N = N"PQRST" DISPLAY "5 FALSE NATIONAL"
           ELSE DISPLAY "5 FALSE WRONG NATIONAL".
           IF W-B = B"01001" DISPLAY "5 FALSE BIT"
           ELSE DISPLAY "5 FALSE WRONG BIT".
           MOVE 2 TO N.
           MOVE "T" TO P.
           PERFORM CALL-P.
           IF W-N = N"UVcde" DISPLAY "2 TRUE  NATIONAL"
           ELSE DISPLAY "2 TRUE  WRONG NATIONAL".
           IF W-B = B"10001" DISPLAY "2 TRUE  BIT"
           ELSE DISPLAY "2 TRUE  WRONG BIT".
           MOVE 2 TO N.
           MOVE "F" TO P.
           PERFORM CALL-P.
           IF W-N = N"PQcde" DISPLAY "2 FALSE NATIONAL"
           ELSE DISPLAY "2 FALSE WRONG NATIONAL".
           IF W-B = B"01110" DISPLAY "2 FALSE BIT"
           ELSE DISPLAY "2 FALSE WRONG BIT".
           MOVE 0 TO N.
           MOVE "T" TO P.
           PERFORM CALL-P.
           IF W-N = N"abcde" DISPLAY "0 TRUE  NATIONAL"
           ELSE DISPLAY "0 TRUE  WRONG NATIONAL".
           IF W-B = B"01001" DISPLAY "0 TRUE  BIT"
           ELSE DISPLAY "0 TRUE  WRONG BIT".
           MOVE 0 TO N.
           MOVE "F" TO P.
           PERFORM CALL-P.
           IF W-N = N"abcde" DISPLAY "0 FALSE NATIONAL"
           ELSE DISPLAY "0 FALSE WRONG NATIONAL".
           IF W-B = B"10110" DISPLAY "0 FALSE BIT"
           ELSE DISPLAY "0 FALSE WRONG BIT".
           STOP RUN.
       CALL-P.
           MOVE N"abcde" TO W-N.
           IF P = "T" MOVE B"01001" TO W-B
           ELSE MOVE B"10110" TO W-B.
           CALL "SETBNGS" USING W-N W-B N P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETBNGS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LN-G GROUP-USAGE IS NATIONAL.
           88  LN-ON VALUE N"UVWXY" WHEN SET TO FALSE N"PQRST".
           02  EN PIC N OCCURS 0 TO 5 TIMES DEPENDING ON LN.
       01  LB-G GROUP-USAGE IS BIT.
           88  LB-ON VALUE B"10110" WHEN SET TO FALSE B"01001".
           02  EB PIC 1 OCCURS 0 TO 5 TIMES DEPENDING ON LN.
       01  LN PIC 9.
       01  LP PIC X.
       PROCEDURE DIVISION USING LN-G LB-G LN LP.
       SUB-P.
           IF LP = "T"
               SET LN-ON TO TRUE
               SET LB-ON TO TRUE
           ELSE
               SET LN-ON TO FALSE
               SET LB-ON TO FALSE
           END-IF.
           GOBACK.
       END PROGRAM SETBNGS.
       END PROGRAM SETBNG.
