      *>--- conformance-case
      *> id: pb8562-outer-perform-not-closed-around-perform-location
      *> rules: [FMT-14.9.28.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 prints END-PERFORM of the exception-checking
      *> PERFORM outside brackets, so it is required. The PERFORM of
      *> line 17 has none: the one END-PERFORM closes the PERFORM of
      *> line 20, whose LOCATION phrase is legal without the optional
      *> word WITH (kb/Work PB8562).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8562N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           PERFORM
             DISPLAY "A"
           WHEN EC-SIZE
             PERFORM LOCATION CONTINUE
             WHEN EC-DATA CONTINUE END-PERFORM
           DISPLAY "T"
           STOP RUN.
