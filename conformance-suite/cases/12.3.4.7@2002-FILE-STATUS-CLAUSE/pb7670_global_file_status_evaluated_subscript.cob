      *>--- conformance-case
      *> id: pb7670_global_file_status_evaluated_subscript
      *> rules: [2002-GR-12.3.4.7.3-1, 2002-SR-12.3.4.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7670. The FILE STATUS operand of a GLOBAL file has a
      *> subscript that is an arithmetic expression with a division
      *> and a function (§2002:8.4.1.2.1), and programs contained
      *> directly and indirectly write the file. §2002:12.3.4.7.3
      *> GR1's NOTE: "In the case where a file-name is global and
      *> data-name-1 is not, data-name-1 is updated by references to
      *> file-name in contained programs even though data-name-1 is a
      *> local name." The subscript is evaluated when each statement
      *> identifies the operand (§2002:14.5.4).
      *>
      *> Derived. FS (FUNCTION MOD (I, 4) / 1 + 1) is FS (1) for the
      *> OPEN with I = 4, FS (3) for the contained program's WRITE
      *> with I = 2, FS (4) for the WRITE of the program contained in
      *> a contained program with I = 3, and FS (2) for the CLOSE with
      *> I = 5. Each stores "00", and the others keep their dashes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670GO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7670-global.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (FUNCTION MOD (I, 4) / 1 + 1).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF IS GLOBAL.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 4 TIMES.
       01  I  PIC 9 VALUE 4.
       PROCEDURE DIVISION.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           DISPLAY FS-TAB
           MOVE 2 TO I
           CALL "PB7670GI"
           DISPLAY FS-TAB
           MOVE 3 TO I
           CALL "PB7670GM"
           DISPLAY FS-TAB
           MOVE 5 TO I
           CLOSE SQF
           DISPLAY FS-TAB
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670GI.
       PROCEDURE DIVISION.
           WRITE SQ-REC FROM "AAAA"
           GOBACK.
       END PROGRAM PB7670GI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670GM.
       PROCEDURE DIVISION.
           CALL "PB7670GD"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7670GD.
       PROCEDURE DIVISION.
           WRITE SQ-REC FROM "BBBB"
           GOBACK.
       END PROGRAM PB7670GD.
       END PROGRAM PB7670GM.
       END PROGRAM PB7670GO.
