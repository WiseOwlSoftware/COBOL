      *>--- conformance-case
      *> id: pb8562-outer-perform-not-closed-around-perform-goback
      *> rules: [FMT-14.9.28.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 prints END-PERFORM of the inline PERFORM
      *> outside brackets, so it is required. The PERFORM of line 15
      *> has none: the one END-PERFORM closes the PERFORM of line 16,
      *> whose statement is GOBACK (kb/Work PB8562).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8562G.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
             PERFORM GOBACK END-PERFORM
           DISPLAY "T"
           STOP RUN.
