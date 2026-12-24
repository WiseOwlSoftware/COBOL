      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-20-2
      *> rules: [2002-GR-14.8.26.3-20, 2014-GR-14.9.26.3-20,
      *>    2014-GR-14.9.26.3-22]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-18, 2002-B.3-24, 2002-B.3-28, 2014-A.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR20: the SHARING phrase of the OPEN
      *> statement takes precedence over the SHARING clause of the
      *> file control entry. Both files share with all other, so the
      *> second OPEN succeeds; under OPEN SHARING WITH NO OTHER the
      *> other connector of the same physical file is refused with a
      *> file sharing conflict (61), whichever device class assigns
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-PR ASSIGN TO PRINTER "SHR.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PR-ST
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
           SELECT F-DK ASSIGN TO DISK "SHR.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS DK-ST
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-PR.
       01 PR-REC PIC X(5).
       FD F-DK.
       01 DK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 PR-ST PIC XX.
       01 DK-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-PR
           DISPLAY "PR=" PR-ST
           OPEN EXTEND F-DK
           DISPLAY "DK=" DK-ST
           CLOSE F-DK F-PR
           OPEN OUTPUT SHARING WITH NO OTHER F-PR
           DISPLAY "PR-NO=" PR-ST
           OPEN EXTEND F-DK
           DISPLAY "DK-NO=" DK-ST
           CLOSE F-PR
           OPEN EXTEND SHARING WITH NO OTHER F-DK
           DISPLAY "DK2=" DK-ST
           OPEN EXTEND F-PR
           DISPLAY "PR2=" PR-ST
           CLOSE F-DK
           STOP RUN.
