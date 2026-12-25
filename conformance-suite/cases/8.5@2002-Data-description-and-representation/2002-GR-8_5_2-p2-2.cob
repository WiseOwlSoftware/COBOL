      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p2-2
      *> rules: [2002-GR-8.5.2-p2, 2014-GR-8.5.2-p2]
      *> flag: {kind: syntax, at: [2002, 2014], why: "The INSPECT
      *>    violates syntax rule 1 of the statement"}
      *> control: inspect_of_a_weakly_typed_group_control
      *> source-format: fixed
      *>---
      *> §2002:8.5.2 and §2014:8.5.2: "Both the class and the
      *> category of a strongly-typed group item are the type-name
      *> specified in the TYPE clause". So R is no alphanumeric group
      *> item, and §2002:14.8.21.2 SR1 (§2014:14.9.21.2 SR1) asks:
      *> "Identifier-1 shall reference either an alphanumeric or
      *> national group item or an elementary item described
      *> implicitly or explicitly as usage display or national."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA PIC X(3).
       01 R TYPE T.
       01 N PIC 9 VALUE 0.
       01 NE PIC X.
       PROCEDURE DIVISION.
       M-P.
           MOVE "AXA" TO TA OF R
<<         INSPECT R TALLYING N FOR ALL "A"
           MOVE N TO NE
           DISPLAY NE
           STOP RUN.
