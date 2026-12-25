      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-literal-flagged
      *> rules: [2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> flag: {kind: syntax, at: [2002, 2014], unclosed: "the literal
      *>    has no closing quotation symbol"}
      *> control: 2002-SR-7_1-p2-falsepath-control
      *> source-format: fixed
      *>---
      *> §2002:7.1: "The following elements and the separators required
      *> to distinguish them shall be syntactically correct in the
      *> initial source text and library text: ... alphanumeric,
      *> boolean, and national literals". The false path of the >>IF is
      *> initial source text; step 1 lets its lines be omitted from the
      *> expanded compilation group, not break the rule. The line whose
      *> sequence number area reads << holds an alphanumeric literal
      *> with no closing quotation mark, the one violation. Its control
      *> is 2002-SR-7_1-p2-falsepath-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPLIT.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
<<     01 W-OPEN PIC X(4) VALUE "OPEN.
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
