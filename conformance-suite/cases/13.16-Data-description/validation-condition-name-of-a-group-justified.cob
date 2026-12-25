      *>--- conformance-case
      *> id: validation-condition-name-of-a-group-justified
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24,
      *>    2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the JUSTIFIED clause of an item of the conditional
      *>    group is in the source text"}
      *> control: validation-condition-name-of-a-group-justified-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of FORMATS 3 AND 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a condition-name may be associated with
      *> any entry except "d) A group containing items described with a
      *> JUSTIFIED or SYNCHRONIZED clause."
      *> The condition-name is one of format 4 (IS VALID), and an item
      *> of its group is JUSTIFIED. pb488-cond-var-group-justified has
      *> the condition-name of format 3. A compiler that checks the
      *> group in the entries of format 3 only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06VJG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         88  G-COND VALUE "ABCD" IS VALID.
           05  X PIC X(2) JUSTIFIED RIGHT.
           05  Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
