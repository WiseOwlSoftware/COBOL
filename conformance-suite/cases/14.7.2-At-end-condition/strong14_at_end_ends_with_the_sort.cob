      *>--- conformance-case
      *> id: strong14_at_end_ends_with_the_sort
      *> rules: [GR-14.7.2-p1, 2014-GR-14.7.1-p1, 2002-GR-14.6.1-p1,
      *>    SR-14.9.40.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.2, §2014:14.7.1, §2002:14.6.1: the at end condition
      *> of a sort-merge file exists when the sort operation has
      *> returned all of its records, and "no longer exists when the
      *> execution of the SORT or MERGE operation referencing the
      *> sort-merge file terminates". The same sort-merge file is
      *> sorted twice. A compiler that lets the condition of the first
      *> SORT live on would take the AT END phrase at the first RETURN
      *> of the second SORT, and print no record of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ATES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "S14ATES.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R.
          05 SW-K PIC 9.
          05 SW-T PIC X(3).
       WORKING-STORAGE SECTION.
       01 AT-END-MET PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM 2 TIMES
               SORT SW ON ASCENDING KEY SW-K
                   INPUT PROCEDURE IS IN-S
                   OUTPUT PROCEDURE IS OUT-S
           END-PERFORM
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "2TWO" TO SW-R
           RELEASE SW-R
           MOVE "1ONE" TO SW-R
           RELEASE SW-R.
       OUT-S SECTION.
       OUT-P.
           MOVE "N" TO AT-END-MET
           PERFORM UNTIL AT-END-MET = "Y"
               RETURN SW RECORD
                   AT END MOVE "Y" TO AT-END-MET
                          DISPLAY "AT END"
                   NOT AT END DISPLAY SW-T
               END-RETURN
           END-PERFORM.
