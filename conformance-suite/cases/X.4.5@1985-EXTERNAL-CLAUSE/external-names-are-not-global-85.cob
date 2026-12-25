      *>--- conformance-case
      *> id: external-names-are-not-global-85
      *> rules: [1985-GR-X.4.5.4-3, 1985-GR-X.1.3.4-p4,
      *>    1985-GR-X.4.2.1-p1, 1985-SR-IV.4.3.8.1-p2,
      *>    1985-GR-X.1.3.6-1, 1985-GR-X.1.3.7-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.5.4 GR3: "Use of the EXTERNAL clause does not imply
      *> that the associated file-name or data-name is a global name."
      *> The middle program TXLM declares the data-name D and the
      *> file-name FA with EXTERNAL and without GLOBAL, so both names
      *> are local to it. The inner program TXLI declares neither, and
      *> its D and FA are the global ones of the outer program TXLO:
      *> OUTDT and the record OUTFL of TXLO.DAT.
      *> A compiler that makes an external name global prints EXTDT and
      *> EXTFL for TXLI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXLO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "TXLO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA GLOBAL.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  D GLOBAL PIC X(5) VALUE "OUTDT".
       PROCEDURE DIVISION.
       P-O.
           OPEN OUTPUT FA.
           MOVE "OUTFL" TO FREC.
           WRITE FREC.
           CLOSE FA.
           CALL "TXLM".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXLM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "TXLM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA EXTERNAL.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  D EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
       P-M.
           OPEN OUTPUT FA.
           MOVE "EXTFL" TO FREC.
           WRITE FREC.
           CLOSE FA.
           MOVE "EXTDT" TO D.
           CALL "TXLI".
           DISPLAY "M " D.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXLI.
       PROCEDURE DIVISION.
       P-I.
           DISPLAY "I " D.
           OPEN INPUT FA.
           READ FA AT END DISPLAY "I END".
           DISPLAY "I " FREC.
           CLOSE FA.
           EXIT PROGRAM.
       END PROGRAM TXLI.
       END PROGRAM TXLM.
       END PROGRAM TXLO.
