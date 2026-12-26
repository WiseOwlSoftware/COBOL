      *>--- conformance-case
      *> id: open-input-does-not-create-an-optional-file-85
      *> rules: [1985-GR-VII.1.3.5-L2.1]
      *> accept: [85]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5, I-O status 05: "An OPEN statement is
      *> successfully executed but the referenced optional file is not
      *> present at the time the OPEN statement is executed. If the
      *> open mode is I-O or extend, the file has been created."
      *> The input mode is not among them. The first OPEN INPUT finds
      *> no file, 05, and creates none, so the second finds none
      *> either, 05 again, and its READ has no record. OPEN EXTEND then
      *> gives 05 and creates the file: the third OPEN INPUT is 00.
      *> Fails if OPEN INPUT creates the file (00 at the second), or if
      *> OPEN EXTEND does not (05 at the third).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3OPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "P7S3OPT.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F.
           DISPLAY "INPUT " FS.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "INPUT " FS.
           READ F AT END DISPLAY "AT END " FS.
           CLOSE F.
           OPEN EXTEND F.
           DISPLAY "EXTEND " FS.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "INPUT " FS.
           CLOSE F.
           STOP RUN.
