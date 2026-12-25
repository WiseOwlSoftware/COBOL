      *>--- conformance-case
      *> id: w85_pb7024_code_set_round_trip
      *> rules: [1985-GR-IV.4.3.1.2-p6, 1985-SR-VI.5.12.3-3]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:IV.4.3.1.2 p6: "None of the clauses used
      *> to describe the data in the logical record have any effect on
      *> this transfer." The record is placed by group MOVEs, which
      *> bypass JUSTIFIED and BLANK WHEN ZERO, so R-TXT holds "AB" at
      *> the left and R-NUM holds zero shown as "000". A transfer that
      *> applied JUSTIFIED RIGHT or BLANK WHEN ZERO would give back
      *> "[   AB   ]"; the record read is the record written:
      *> "[AB   000]" and "[HELLO042]". The paragraph's translation
      *> sentence ("any translation required by the presence of a
      *> CODE-SET clause is accomplished") is not observable: CODE-SET
      *> converts "from/to the native character set during the
      *> execution of an input or output operation" (§1985:VII.3.4.4
      *> GR1b), so a record written and read back through the one
      *> STANDARD-1 description is the same whether or not the medium
      *> holds translated bytes. Only COBOL characters, all of which
      *> STANDARD-1 holds, are written.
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
           MOVE "AB   000" TO CS-REC.
           WRITE CS-REC.
           MOVE "HELLO042" TO CS-REC.
           WRITE CS-REC.
           CLOSE CS-FILE.
           OPEN INPUT CS-FILE.
           MOVE SPACES TO CS-REC.
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           CLOSE CS-FILE.
           STOP RUN.
