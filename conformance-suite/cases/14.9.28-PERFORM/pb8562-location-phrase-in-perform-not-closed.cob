      *>--- conformance-case
      *> id: pb8562-location-phrase-in-perform-not-closed
      *> rules: [FMT-14.9.28.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 Format 3 prints "PERFORM [ WITH LOCATION ]
      *> imperative-statement-1 ... END-PERFORM". WITH is not
      *> underlined, so it is an optional word, and LOCATION is a
      *> reserved word (§2023:8.9), so it names no procedure. The
      *> END-PERFORM of line 22 closes the PERFORM of line 21, and
      *> the PERFORM of line 18 is not closed before the period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8562L.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           PERFORM
             DISPLAY "A"
           WHEN EC-SIZE
           PERFORM LOCATION CONTINUE
           WHEN EC-DATA CONTINUE END-PERFORM
           DISPLAY "T"
           STOP RUN.
