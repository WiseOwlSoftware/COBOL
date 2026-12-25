      *>--- conformance-case
      *> id: 2014-SR-10_6_2-3
      *> rules: [2002-SR-10.5.2-3, 2014-SR-10.6.2-3, SR-10.6.2-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    prototype and the definition: their signatures differ"}
      *> control: 2014-SR-10_6_2-3-ok
      *> source-format: fixed
      *>---
      *> §2014:10.6.2 SR3 (§2002:10.5.2 SR3, §2023:10.6.2 SR3): "the
      *> signatures of these two compilation units shall be the same."
      *> The prototype and the definition have one externalized name,
      *> G162X, and the same returning item. Their formal parameters
      *> differ: PIC 9(4) and PIC X(4). A compiler that compares the
      *> returning items alone accepts the group.
       IDENTIFICATION DIVISION.
<<     FUNCTION-ID. G162P AS "G162X" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L-N PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       END FUNCTION G162P.
       IDENTIFICATION DIVISION.
<<     FUNCTION-ID. G162D AS "G162X".
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L-N PIC X(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION G162D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
