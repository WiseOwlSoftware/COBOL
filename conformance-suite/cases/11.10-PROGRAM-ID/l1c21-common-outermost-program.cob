      *>--- conformance-case
      *> id: l1c21-common-outermost-program
      *> rules: [SR-11.10.3-4, 2014-SR-11.10.2-4, 2002-SR-11.9.2-4,
      *>    1985-SR-X.3.1.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: l1c21-common-outermost-program-control
      *> source-format: fixed
      *>---
      *> ISO §2023:11.10.3 SR4 — COMMON on an OUTERMOST program is illegal
      *> "The COMMON clause may be specified only if the program is
      *> contained within another program."
      *>   cite.py --check 11.10.3 -> OK  §2023:11.10.3 SR4  (Syntax rules)
      *> L1C21J is the outermost program of its compilation group (it
      *> is contained in nothing), yet its PROGRAM-ID says IS COMMON.
      *> Everything else is valid in every edition, so the only reason
      *> to reject is SR4: COBOL0887 ("COMMON may be specified only
      *> in a CONTAINED program"). Its contained program L1C21K, which
      *> MAY be COMMON, is present to show that the diagnostic keys on
      *> containment and not on the clause itself.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. L1C21J IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21K IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "K"
           EXIT PROGRAM.
       END PROGRAM L1C21K.
       END PROGRAM L1C21J.
