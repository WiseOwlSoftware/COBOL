      *>--- conformance-case
      *> id: file-connectors-of-one-name-are-internal-85
      *> rules: [1985-GR-X.1.3.4-p6, 1985-GR-X.4.2.1-p1,
      *>    1985-GR-X.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.4 p6: "If the file connector does not have the
      *> external attribute, it is internal to the program in which the
      *> associated file-name is described."
      *> Two separately compiled programs describe the file-name F1
      *> without EXTERNAL, each for a file of its own. TICA has its F1
      *> open and written to when it calls TICB. The F1 of TICB is
      *> another file connector, which is not open: its OPEN is
      *> successful, 00, where an OPEN of a file that is open gives 41
      *> (§1985:VII.1.3.5). When TICB has closed its F1, that of TICA is
      *> still open: the second WRITE is successful, and the file holds
      *> both records.
      *> A compiler that keeps one connector for the name shows 41 or a
      *> failed WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TICA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TICA.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT F1.
           MOVE "AAAA1" TO FREC.
           WRITE FREC.
           CALL "TICB".
           MOVE "AAAA2" TO FREC.
           WRITE FREC.
           DISPLAY "A WRITE " FS.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "A END".
           DISPLAY "A " FREC.
           READ F1 AT END DISPLAY "A END".
           DISPLAY "A " FREC.
           CLOSE F1.
           STOP RUN.
       END PROGRAM TICA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TICB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TICB.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT F1.
           DISPLAY "B OPEN " FS.
           MOVE "BBBB1" TO FREC.
           WRITE FREC.
           CLOSE F1.
           DISPLAY "B CLOSE " FS.
           EXIT PROGRAM.
       END PROGRAM TICB.
