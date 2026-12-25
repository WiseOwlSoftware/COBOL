      *>--- conformance-case
      *> id: linkage-index-name-of-a-non-operand-85
      *> rules: [1985-GR-X.5.1-4]
      *> flag: {kind: syntax, at: [85], why: "the USING phrase and
      *>    the reference both stand in the source text of the called
      *>    program"}
      *> control: linkage-index-name-of-a-non-operand-85-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.1 GR4: "Data items defined in the Linkage Section of
      *> the called program may be referenced within the Procedure
      *> Division of that program if, and only if, they satisfy one of
      *> the following conditions", of which one is: "They are
      *> condition-names or index-names associated with data items that
      *> satisfy any of the above four conditions." LK-ZX is an
      *> index-name of LK-ZE, which belongs to LK-Z, and LK-Z is no
      *> operand of the USING phrase and belongs to none. So the marked
      *> reference is not allowed. The control names LK-Z in the USING
      *> phrase of both programs. Fails if a compiler looks only at
      *> references to items described without such an association.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIXM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LIXS" USING W-A.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIXS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z.
           05  LK-ZE PIC X OCCURS 4 TIMES INDEXED BY LK-ZX.
       PROCEDURE DIVISION USING LK-A.
       P1.
<<         SET LK-ZX TO 2.
           EXIT PROGRAM.
       END PROGRAM P3LIXS.
       END PROGRAM P3LIXM.
