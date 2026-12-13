      *>--- conformance-case
      *> id: w85_pb7024_code_set_round_trip
      *> rules: [1985-GR-IV.4.3.1.2-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:IV.4.3.1.2: "When a logical record is
      *> transferred to or from a physical unit, any translation
      *> required by the presence of a CODE-SET clause is accomplished.
      *> ... None of the clauses used to describe the data in the
      *> logical record have any effect on this transfer." CODE-SET
      *> converts "from/to the native character set during the
      *> execution of an input or output operation" (§1985:VII.3.4.4
      *> GR1b), so a record written and read back through the one
      *> STANDARD-1 description is the record written, whatever the
      *> native set or the bytes on the medium; JUSTIFIED and BLANK
      *> WHEN ZERO act on the MOVEs and not on the transfer:
      *> "[   AB   ]" and "[HELLO042]". Only COBOL characters, all of
      *> which STANDARD-1 holds, are written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CSRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "W85CSRT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           LABEL RECORDS ARE STANDARD
           CODE-SET IS ASC.
       01  CS-REC.
           05  R-TXT         PIC X(5) JUSTIFIED RIGHT.
           05  R-NUM         PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE.
           MOVE "AB" TO R-TXT.
           MOVE 0 TO R-NUM.
           WRITE CS-REC.
           MOVE "HELLO" TO R-TXT.
           MOVE 42 TO R-NUM.
           WRITE CS-REC.
           CLOSE CS-FILE.
           MOVE SPACES TO CS-REC.
           OPEN INPUT CS-FILE.
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           CLOSE CS-FILE.
           STOP RUN.
