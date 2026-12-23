      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-copy-flagged
      *> rules: [2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-7_1-p2-falsepath-control
      *> source-format: fixed
      *>---
      *> §2002:7.1: "The following elements and the separators required
      *> to distinguish them shall be syntactically correct in the
      *> initial source text and library text: COPY statements ...".
      *> The false path of the >>IF is initial source text. The line
      *> whose sequence number area reads << is a COPY statement with no
      *> text-name-1 or literal-1 (§2002:7.1.2.1 general format), the one
      *> violation. Its control is 2002-SR-7_1-p2-falsepath-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPCPY.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
<<     COPY .
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
