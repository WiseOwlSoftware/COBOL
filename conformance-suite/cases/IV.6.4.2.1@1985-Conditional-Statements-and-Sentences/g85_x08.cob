      *>--- conformance-case
      *> id: g85_x08
      *> rules: [1985-GR-IV.6.4.2.1.1-2, 1985-GR-IV.6.4.2.1.1.1-1,
      *>    1985-SR-IV.6.4.2.3.1-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: g85_x37
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR2: "A READ statement that specifies the AT
      *> END, NOT AT END, INVALID KEY, or NOT INVALID KEY phrase." is a
      *> conditional statement. An imperative statement "is a
      *> conditional statement that is delimited by its explicit scope
      *> terminator" (§1985:IV.6.4.2.3.1), and in an in-line PERFORM
      *> only imperative-statement-1 may stand (§1985:VI.6.21.2). The
      *> marked statement has the AT END phrase and no END-READ, so it
      *> is not an imperative statement. Fails if the READ with the AT
      *> END phrase is taken for one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85X08S".
       DATA DIVISION.
       FILE SECTION.
       FD  SF LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SF.
       D-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P0.
           PERFORM
<<             READ SF AT END DISPLAY "R"
           END-PERFORM.
           STOP RUN.
