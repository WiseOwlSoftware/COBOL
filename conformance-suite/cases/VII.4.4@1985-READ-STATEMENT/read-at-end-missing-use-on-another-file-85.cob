      *>--- conformance-case
      *> id: read-at-end-missing-use-on-another-file-85
      *> rules: [1985-SR-VII.4.4.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-at-end-missing-use-on-another-file-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.4.4.3 SR2: "The AT END phrase must be specified if
      *> no applicable USE AFTER STANDARD EXCEPTION procedure is
      *> specified for file-name-1." The one USE procedure of the
      *> program is that of G, so it is not applicable to F. A compiler
      *> that takes any USE procedure as the excuse accepts the READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RDU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RDUF.DAT".
           SELECT G ASSIGN TO "A3RDUG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       FD  G.
       01  GR PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT G.
           CLOSE G.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
<<         READ F.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
