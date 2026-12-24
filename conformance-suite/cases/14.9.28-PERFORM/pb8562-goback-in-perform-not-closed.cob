      *>--- conformance-case
      *> id: pb8562-goback-in-perform-not-closed
      *> rules: [FMT-14.9.28.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 prints END-PERFORM of the inline PERFORM
      *> outside brackets, so it is required. GOBACK is a reserved word
      *> (§2023:8.9), so after PERFORM it is the statement and names no
      *> procedure. The END-PERFORM of line 18 closes the PERFORM of
      *> line 17, and the PERFORM of line 16 is not closed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8562G.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
             PERFORM GOBACK
             END-PERFORM
           DISPLAY "T".
           STOP RUN.
