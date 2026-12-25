      *>--- conformance-case
      *> id: read-relative-use-of-another-file-85
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-relative-use-of-another-file-85-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The one USE
      *> procedure of the program is that of G, so it is not applicable
      *> to F. A compiler that takes any USE procedure as the excuse
      *> accepts the READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RUR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RURF.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT G ASSIGN TO "A3RURG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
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
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
