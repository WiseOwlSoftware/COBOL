      *>--- conformance-case
      *> id: pb6854-seq-varying-depending-on-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record of a SEQUENTIAL file whose FD has no GLOBAL
      *> clause and whose RECORD IS VARYING clause names a DEPENDING ON item,
      *> RLEN, that is the container's ordinary item (not global).
      *> §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical record
      *> of the file; §1985:X.4.6.4 GR2 lets the contained program reference
      *> it. §1985:VII.3.8.4 GR10a: "If data-name-1 is specified, by the
      *> content of the data item referenced by data-name-1" the number of
      *> character positions in the record is determined during a WRITE; the
      *> contained program never names RLEN.
      *> Expected, by the rules: RLEN = 3 and WRITE of "ABCDEFGH" puts "ABC"
      *> on the medium; RLEN = 6 and WRITE of "UVWXYZ12" puts "UVWXYZ". Each
      *> READ back sets RLEN to the size just read (§1985:VII.3.8.4 GR11:
      *> "the contents of the data item referenced by data-name-1 will
      *> indicate the number of character positions in the record just
      *> read"), so the display is "[3 ABC]" and "[6 UVWXYZ]".
      *> The file has no FILE STATUS clause, so RLEN is the only item of its
      *> clauses the contained program's WRITE needs a place for. A compiler
      *> that gives the contained program no place for RLEN crashes; one that ignores it writes 8 bytes and prints "[8 ...]".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854v.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON RLEN.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  RLEN PIC 9.
       01  RSHOW PIC X.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGH" TO STAGE.
           MOVE 3 TO RLEN.
           CALL "PB6854VW".
           MOVE "UVWXYZ12" TO STAGE.
           MOVE 6 TO RLEN.
           CALL "PB6854VW".
           CLOSE SF.
           OPEN INPUT SF.
           MOVE 0 TO RLEN.
           READ SF AT END DISPLAY "EOF".
           MOVE RLEN TO RSHOW.
           DISPLAY "[" RSHOW " " SREC(1:RLEN) "]".
           READ SF AT END DISPLAY "EOF".
           MOVE RLEN TO RSHOW.
           DISPLAY "[" RSHOW " " SREC(1:RLEN) "]".
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854VW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6854VW.
       END PROGRAM PB6854V.
