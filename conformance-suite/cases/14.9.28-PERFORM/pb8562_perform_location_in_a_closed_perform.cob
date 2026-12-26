      *>--- conformance-case
      *> id: pb8562_perform_location_in_a_closed_perform
      *> rules: [FMT-14.9.28.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 requires END-PERFORM of each inline PERFORM.
      *> Both are written here, so the first PERFORM LOCATION is a
      *> statement of the WHEN phrase, which no exception selects: A,
      *> then T. The second one stands in imperative-statement-1 of
      *> its outer PERFORM and runs: B, then U.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8562C.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
             DISPLAY "A"
           WHEN EC-SIZE
             PERFORM LOCATION DISPLAY "W"
             WHEN EC-DATA CONTINUE END-PERFORM
           END-PERFORM
           DISPLAY "T"
           PERFORM
             PERFORM LOCATION DISPLAY "B"
             WHEN EC-DATA CONTINUE END-PERFORM
           WHEN EC-SIZE CONTINUE
           END-PERFORM
           DISPLAY "U"
           STOP RUN.
