      *>--- conformance-case
      *> id: 2014-SR-7_2_1_3-p2
      *> rules: [2014-SR-7.2.1.3-p2, 1985-SR-III.2-p230,
      *>    2002-SR-7.1.1.3-p2, SR-7.2.2.4-p2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-7_2_1_3-p2-control
      *> source-format: fixed
      *>---
      *> §2014:7.2.1.3: "The opening pseudo-text delimiter and the
      *> closing pseudo-text delimiter consist of the two contiguous
      *> COBOL characters '=='." (§1985:III.2: "Two contiguous equal
      *> sign (=) characters used to delimit pseudo-text.")
      *> The two equal signs that open pseudo-text-1 of the marked
      *> REPLACE statement have a space between them, so they are no
      *> pseudo-text delimiter. Fails if two equal signs are taken for
      *> the delimiter whatever stands between them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTSPC.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE = =ZZ== BY ==DISPLAY==.
           DISPLAY "OK".
           STOP RUN.
