      *>--- conformance-case
      *> id: g85_x13
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: g85_x38
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR3: "A WRITE statement that specifies the
      *> INVALID KEY, NOT INVALID KEY, END-OF-PAGE, or NOT END-OF-PAGE
      *> phrase." is a conditional statement. An imperative statement
      *> "is a conditional statement that is delimited by its explicit
      *> scope terminator" (§1985:IV.6.4.2.3.1), and in an in-line
      *> PERFORM only imperative-statement-1 may stand
      *> (§1985:VI.6.21.2). The marked statement has the NOT INVALID KEY
      *> phrase and no END-WRITE, so it is not an imperative statement.
      *> Fails if the WRITE with the NOT INVALID KEY phrase is taken for
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85X13X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  XF LABEL RECORDS ARE STANDARD.
       01  XREC.
           05  XKEY PIC X(4).
           05  XDAT PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
<<             WRITE XREC NOT INVALID KEY DISPLAY "W"
           END-PERFORM.
           STOP RUN.
