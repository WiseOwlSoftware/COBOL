      *>--- conformance-case
      *> id: e85-label-records-omitted-rel-idx
      *> rules: [1985-FMT-VIII.3.2.2, 1985-FMT-IX.3.2.2,
      *>    1985-FMT-X.4.2.2, 1985-GR-VIII.3.2.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.3.2.2 and §1985:IX.3.2.2 (THE FILE DESCRIPTION
      *> ENTRY), the format of the LABEL RECORDS clause: STANDARD or
      *> OMITTED, with RECORD IS or RECORDS ARE. The clause OMITTED is
      *> written for a relative file and for an indexed file, in both
      *> spellings, and each file is written and read back. A compiler
      *> that knows only STANDARD for these organizations refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A22.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "E85A22L.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "E85A22X.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  L
           LABEL RECORDS ARE OMITTED.
       01  L-R PIC X(4).
       FD  X
           LABEL RECORD IS OMITTED.
       01  X-R.
           05 XK PIC X(2).
           05 XV PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT L X.
           MOVE "REL1" TO L-R.
           WRITE L-R INVALID KEY DISPLAY "L INVALID".
           MOVE "IDX1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "X INVALID".
           CLOSE L X.
           OPEN INPUT L X.
           READ L AT END DISPLAY "L END".
           READ X AT END DISPLAY "X END".
           DISPLAY L-R " " X-R.
           CLOSE L X.
           STOP RUN.
