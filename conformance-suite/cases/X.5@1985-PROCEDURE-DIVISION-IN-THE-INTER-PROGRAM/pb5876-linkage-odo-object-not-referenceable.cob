      *>--- conformance-case
      *> id: pb5876-linkage-odo-object-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the USING phrase and the
      *>    reference both stand in the source text of the called program"}
      *> control: pb5876-linkage-odo-object-using-operand
      *>---
      *> §1985:X.5.1 GR4: "Data items defined in the Linkage Section of
      *> the called program may be referenced within the Procedure
      *> Division of that program if, and only if, they satisfy one of
      *> the following conditions"
      *> §1985:IV.4.4.1: "Such an implicit reference occurs if and only
      *> if the data item contributes to the execution of the
      *> statement."
      *> LN, the object of the OCCURS DEPENDING ON clause, fixes the
      *> length of L1, so DISPLAY L1 refers to LN; its record L2 is no
      *> operand of the USING phrase. The control names L2 in the
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1.
          05 W1E PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "AAAAA" TO W1.
           CALL "PB5876S" USING W1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5876S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1E PIC X OCCURS 1 TO 5 DEPENDING ON LN.
       01 L2.
          05 LN PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
<<         DISPLAY "S L1=" L1.
           EXIT PROGRAM.
       END PROGRAM PB5876S.
       END PROGRAM PB5876A.
