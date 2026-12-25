      *>--- conformance-case
      *> id: g85_x14
      *> rules: [1985-GR-IV.6.4.2.1.1-3, 1985-GR-IV.6.4.2.1.1.1-3,
      *>    1985-SR-IV.6.4.2.3.1-p2]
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
      *> (§1985:VI.6.21.2). The marked statement has the END-OF-PAGE
      *> phrase and no END-WRITE, so it is not an imperative statement.
      *> Fails if the WRITE with the END-OF-PAGE phrase is taken for
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "G85X14P".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LABEL RECORDS ARE OMITTED
           LINAGE IS 5 LINES WITH FOOTING AT 3.
       01  PREC PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PRTF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
<<             WRITE PREC AT END-OF-PAGE DISPLAY "W"
           END-PERFORM.
           STOP RUN.
