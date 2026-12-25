      *>--- conformance-case
      *> id: 1985-GR-X_5_1-4
      *> rules: [1985-GR-X.5.1-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the USING phrase and the
      *>    reference both stand in the source text of the called program"}
      *> control: 1985-GR-X_5_1-4-control
      *>---
      *> §1985:X.5.1 GR4: "Data items defined in the Linkage Section of
      *> the called program may be referenced within the Procedure
      *> Division of that program if, and only if, they satisfy one of
      *> the following conditions"
      *> LK-B is no operand of the USING phrase, belongs to none and
      *> redefines or renames none, so the MOVE to it is not allowed.
      *> The control names LK-B in the USING phrase of both programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKREFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "LKREFS" USING W-A.
           DISPLAY W-A " " W-B.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKREFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-B PIC X(4).
       PROCEDURE DIVISION USING LK-A.
       P1.
<<         MOVE LK-A TO LK-B.
           EXIT PROGRAM.
       END PROGRAM LKREFS.
       END PROGRAM LKREFM.
