      *>--- conformance-case
      *> id: names-not-global-in-the-middle-program-85
      *> rules: [1985-GR-X.1.3.3-p6, 1985-GR-X.1.3.4-p4,
      *>    1985-GR-X.1.3.8.2-3, 1985-GR-X.4.2.1-p1, 1985-GR-X.4.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.3 p6: "If a data-name, a file-name, or a
      *> condition-name declared in a data description entry is not
      *> global, the name is local."
      *> The outer program TLVO and the middle one TLVM declare the same
      *> data-name D, condition-name C, file-name FA and record-name
      *> FREC; only the outer ones are global. The names of TLVM are
      *> local, so the inner program TLVI, which declares nothing,
      *> refers to those of TLVO (§1985:X.1.3.8.2 GR3b): OUTDT, C true,
      *> and the record of TLVO.DAT, OUTFL. TLVM refers to its own.
      *> A compiler that lets a contained program see the local names of
      *> its container prints MIDDT, OFF and MIDFL for TLVI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLVO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "TLVO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA GLOBAL.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  D GLOBAL PIC X(5) VALUE "OUTDT".
       01  K GLOBAL PIC X VALUE "1".
           88  C VALUE "1".
       PROCEDURE DIVISION.
       P-O.
           OPEN OUTPUT FA.
           MOVE "OUTFL" TO FREC.
           WRITE FREC.
           CLOSE FA.
           CALL "TLVM".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLVM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "TLVM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  D PIC X(5) VALUE "MIDDT".
       01  K PIC X VALUE "0".
           88  C VALUE "1".
       PROCEDURE DIVISION.
       P-M.
           OPEN OUTPUT FA.
           MOVE "MIDFL" TO FREC.
           WRITE FREC.
           CLOSE FA.
           DISPLAY "M " D.
           IF C DISPLAY "M ON" ELSE DISPLAY "M OFF".
           CALL "TLVI".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLVI.
       PROCEDURE DIVISION.
       P-I.
           DISPLAY "I " D.
           IF C DISPLAY "I ON" ELSE DISPLAY "I OFF".
           OPEN INPUT FA.
           READ FA AT END DISPLAY "I END".
           DISPLAY "I " FREC.
           CLOSE FA.
           EXIT PROGRAM.
       END PROGRAM TLVI.
       END PROGRAM TLVM.
       END PROGRAM TLVO.
