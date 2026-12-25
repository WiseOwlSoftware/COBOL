      *>--- conformance-case
      *> id: linkage-renames-of-a-non-operand-85
      *> rules: [1985-GR-X.5.1-4]
      *> flag: {kind: syntax, at: [85], why: "the USING phrase and
      *>    the reference both stand in the source text of the called
      *>    program"}
      *> control: linkage-renames-of-a-non-operand-85-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.1 GR4: "Data items defined in the Linkage Section of
      *> the called program may be referenced within the Procedure
      *> Division of that program if, and only if, they satisfy one of
      *> the following conditions", of which one is: "They are defined
      *> with a REDEFINES or RENAMES clause, the object of which
      *> satisfies the above conditions." LK-ZR renames items of LK-Z,
      *> and LK-Z is no operand of the USING phrase and belongs to
      *> none. So the marked reference is not allowed. The control
      *> names LK-Z in the USING phrase of both programs. Fails if a
      *> compiler looks only at references to items described without
      *> such an association.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LRNS" USING W-A.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z.
           05  LK-Z1 PIC X(2).
           05  LK-Z2 PIC X(2).
       66  LK-ZR RENAMES LK-Z1 THRU LK-Z2.
       PROCEDURE DIVISION USING LK-A.
       P1.
<<         MOVE LK-ZR TO LK-A.
           EXIT PROGRAM.
       END PROGRAM P3LRNS.
       END PROGRAM P3LRNM.
