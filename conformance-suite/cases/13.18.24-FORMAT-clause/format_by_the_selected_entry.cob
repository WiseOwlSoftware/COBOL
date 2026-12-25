      *>--- conformance-case
      *> id: format_by_the_selected_entry
      *> rules: [GR-13.18.24.4-2, 2014-GR-13.18.24.3-2,
      *>    2002-GR-13.16.22.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-84, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.4 GR2b (§2014:13.18.24.3, §2002:13.16.22.3):
      *> with several record description entries "the record description
      *> entry identified by the SELECT WHEN clause is selected" for
      *> formatting. GR8: "Signs are presented as SIGN IS LEADING
      *> SEPARATE." S-T describes text and S-N a signed number. The
      *> file is read again with no FORMAT clause, and the signs of
      *> each record are counted: T012 is text and has none, N with
      *> -12 has one minus sign.
      *> Fails if every record is formatted by the first entry (the
      *> number then keeps its internal form, without a sign of its
      *> own) or by the last one (T012 then gets a plus sign).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "fmtsent.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "fmtsent.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  S RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  S-T SELECT WHEN IS-T.
           05  T-KEY PIC X.
               88  IS-T VALUE "T".
           05  T-TXT PIC X(3).
       01  S-N SELECT WHEN IS-N.
           05  N-KEY PIC X.
               88  IS-N VALUE "N".
           05  N-NUM PIC S9(3).
       FD  B RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
       01  B-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  M     PIC X(80).
       01  N-MIN PIC 9.
       01  N-PLU PIC 9.
       01  E-M   PIC Z9.
       01  E-P   PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S
           MOVE "T" TO T-KEY
           MOVE "012" TO T-TXT
           WRITE S-T
           MOVE "N" TO N-KEY
           MOVE -12 TO N-NUM
           WRITE S-N
           CLOSE S
           OPEN INPUT B
           PERFORM 2 TIMES
               READ B INTO M AT END DISPLAY "NO RECORD" END-READ
               MOVE 0 TO N-MIN N-PLU
               INSPECT M TALLYING N-MIN FOR ALL "-"
                   N-PLU FOR ALL "+"
               MOVE N-MIN TO E-M
               MOVE N-PLU TO E-P
               DISPLAY M (1:1) " MINUS" E-M " PLUS" E-P
           END-PERFORM
           CLOSE B
           STOP RUN.
